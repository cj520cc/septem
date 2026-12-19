import SeptemCore
import SeptemDesign
import SwiftUI

public struct ChemLabView: View {
    public enum ChemTab: String, CaseIterable, Hashable {
        case balance = "方程式配平"
        case periodic = "元素周期表"
        case molecules = "3D 分子"
    }

    public let equations: [ChemEquationPreset]
    public let elements: [ChemElement]
    public let molecules: [MoleculeModel]

    @State private var tab: ChemTab = .balance
    @State private var selectedEqIndex: Int = 1 // Fe + O2 -> Fe3O4 default matching sample
    @State private var coeffs: [Int] = [3, 2, 1]
    @State private var statusMessage: String?

    @State private var selectedElementZ: Int = 6 // Carbon default
    @State private var elementSearch: String = ""

    @State private var selectedMolIndex: Int = 0
    @State private var yaw: Double = 0.55
    @State private var pitch: Double = 0.35

    private let chem = SubjectColorSet.forSubject("chem")

    public init(equations: [ChemEquationPreset], elements: [ChemElement], molecules: [MoleculeModel]) {
        self.equations = equations
        self.elements = elements
        self.molecules = molecules
    }

    public var body: some View {
        VStack(spacing: 16) {
            HStack {
                SegmentedModeBar(items: ChemTab.allCases.map { ($0, $0.rawValue) }, selection: $tab, subject: chem)
                Spacer()
            }
            switch tab {
            case .balance: balancerView
            case .periodic: periodicView
            case .molecules: moleculeView
            }
        }
    }

    // MARK: - Equation Balancer (matches samples/chemistry-balancing.html)

    private var balancerView: some View {
        let eq = equations.indices.contains(selectedEqIndex) ? equations[selectedEqIndex] : ChemEquationPreset(id: "d", reactants: ["Fe", "O2"], products: ["Fe3O4"], condition: "点燃", display: "3Fe + 2O₂ → Fe₃O₄")
        let allSpecies = eq.reactants + eq.products
        let safeCoeffs = coeffs.count == allSpecies.count ? coeffs : Array(repeating: 1, count: allSpecies.count)
        let check = ChemBalancer.checkBalance(reactants: eq.reactants, products: eq.products, coeffs: safeCoeffs)

        return HStack(alignment: .top, spacing: 20) {
            VStack(spacing: 16) {
                PaperCard(padding: 24) {
                    VStack(spacing: 20) {
                        HStack(spacing: 12) {
                            ForEach(Array(eq.reactants.enumerated()), id: \.offset) { idx, formula in
                                if idx > 0 {
                                    Text("+").font(SeptemFonts.mono(20)).foregroundStyle(SeptemPalette.muted)
                                }
                                coeffStepper(formula: formula, value: coeffBinding(index: idx, count: allSpecies.count))
                            }
                            VStack(spacing: 2) {
                                if !eq.condition.isEmpty {
                                    Text(eq.condition).font(SeptemFonts.ui(11)).foregroundStyle(SeptemPalette.muted)
                                }
                                Text("→").font(SeptemFonts.mono(24)).foregroundStyle(SeptemPalette.ink)
                            }
                            ForEach(Array(eq.products.enumerated()), id: \.offset) { idx, formula in
                                if idx > 0 {
                                    Text("+").font(SeptemFonts.mono(20)).foregroundStyle(SeptemPalette.muted)
                                }
                                coeffStepper(formula: formula, value: coeffBinding(index: eq.reactants.count + idx, count: allSpecies.count))
                            }
                        }

                        // Atom balance table
                        VStack(spacing: 0) {
                            HStack {
                                Text("元素").frame(maxWidth: .infinity, alignment: .leading)
                                Text("反应物原子数").frame(maxWidth: .infinity, alignment: .trailing)
                                Text("生成物原子数").frame(maxWidth: .infinity, alignment: .trailing)
                                Text("是否守恒").frame(maxWidth: .infinity, alignment: .trailing)
                            }
                            .font(SeptemFonts.ui(12, weight: .semibold))
                            .foregroundStyle(SeptemPalette.muted)
                            .padding(.horizontal, 14).padding(.vertical, 9)
                            .background(SeptemPalette.panel2)

                            ForEach(check.rows, id: \.element) { r in
                                let ok = r.left == r.right
                                HStack {
                                    Text(r.element).font(SeptemFonts.mono(13.5, weight: .semibold)).frame(maxWidth: .infinity, alignment: .leading)
                                    Text("\(r.left)").font(SeptemFonts.mono(13.5)).frame(maxWidth: .infinity, alignment: .trailing)
                                    Text("\(r.right)").font(SeptemFonts.mono(13.5)).frame(maxWidth: .infinity, alignment: .trailing)
                                    Text(ok ? "✓ 相等" : "✕ 不等")
                                        .font(SeptemFonts.ui(12.5, weight: .medium))
                                        .foregroundStyle(ok ? SeptemPalette.success : SeptemPalette.error)
                                        .frame(maxWidth: .infinity, alignment: .trailing)
                                }
                                .padding(.horizontal, 14).padding(.vertical, 10)
                                .overlay(Divider(), alignment: .bottom)
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(SeptemPalette.border, lineWidth: 1))

                        // Status banner
                        HStack {
                            if check.isMinimal {
                                Text("✓ 已配平，系数为最小整数")
                                    .font(SeptemFonts.ui(13.5, weight: .semibold))
                                    .foregroundStyle(SeptemPalette.success)
                            } else if check.isBalanced {
                                Text("○ 已守恒，但系数可继续约简")
                                    .font(SeptemFonts.ui(13.5, weight: .medium))
                                    .foregroundStyle(SeptemPalette.warning)
                            } else {
                                Text(statusMessage ?? "调整化学计量数使各元素原子守恒")
                                    .font(SeptemFonts.ui(13))
                                    .foregroundStyle(SeptemPalette.muted)
                            }
                            Spacer()
                        }
                        .padding(12)
                        .background(check.isMinimal ? SeptemPalette.successTint : chem.tint)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                        HStack {
                            Button("重置") {
                                coeffs = Array(repeating: 1, count: allSpecies.count)
                                statusMessage = nil
                            }.buttonStyle(PaperSecondaryButtonStyle())
                            Button("提示（自动配平）") {
                                if let solved = ChemBalancer.solve(reactants: eq.reactants, products: eq.products) {
                                    coeffs = solved
                                    statusMessage = "已填入最小整数解"
                                }
                            }.buttonStyle(PaperSecondaryButtonStyle())
                            Spacer()
                            Button("检查") {
                                statusMessage = check.isMinimal ? "配平正确" : "仍有元素不守恒"
                            }.buttonStyle(SubjectPrimaryButtonStyle(subject: chem))
                        }
                    }
                }
            }

            // Preset list (20 classic equations)
            PaperCard(padding: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    SectionLabel("常见方程式 · \(equations.count)")
                    ScrollView {
                        VStack(spacing: 4) {
                            ForEach(Array(equations.enumerated()), id: \.offset) { idx, preset in
                                let active = idx == selectedEqIndex
                                Button {
                                    selectedEqIndex = idx
                                    coeffs = Array(repeating: 1, count: preset.reactants.count + preset.products.count)
                                    statusMessage = nil
                                } label: {
                                    Text(preset.display)
                                        .font(SeptemFonts.mono(11.5))
                                        .foregroundStyle(active ? chem.deep : SeptemPalette.ink2)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.horizontal, 10).padding(.vertical, 8)
                                        .background(active ? chem.tint : Color.clear)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frame(maxHeight: 370)
                }
            }
            .frame(width: 260)
        }
    }

    private func coeffBinding(index: Int, count: Int) -> Binding<Int> {
        Binding(
            get: { coeffs.count == count && index < coeffs.count ? coeffs[index] : 1 },
            set: { newVal in
                if coeffs.count != count { coeffs = Array(repeating: 1, count: count) }
                if index < coeffs.count { coeffs[index] = max(1, min(20, newVal)) }
            }
        )
    }

    private func coeffStepper(formula: String, value: Binding<Int>) -> some View {
        HStack(spacing: 6) {
            VStack(spacing: 2) {
                Button("▲") { value.wrappedValue += 1 }.buttonStyle(.plain).font(.system(size: 9)).foregroundStyle(SeptemPalette.muted)
                Text("\(value.wrappedValue)")
                    .font(SeptemFonts.mono(16, weight: .bold))
                    .foregroundStyle(chem.deep)
                    .frame(width: 28, height: 28)
                    .background(chem.tint)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                Button("▼") { value.wrappedValue = max(1, value.wrappedValue - 1) }.buttonStyle(.plain).font(.system(size: 9)).foregroundStyle(SeptemPalette.muted)
            }
            Text(formula).font(SeptemFonts.mono(19, weight: .semibold)).foregroundStyle(SeptemPalette.ink)
        }
    }

    // MARK: - 118 Element Periodic Table

    private var periodicView: some View {
        let filtered = elementSearch.trimmingCharacters(in: .whitespaces).isEmpty
            ? elements
            : elements.filter {
                $0.symbol.localizedCaseInsensitiveContains(elementSearch) ||
                $0.zh.contains(elementSearch) ||
                $0.en.localizedCaseInsensitiveContains(elementSearch) ||
                String($0.z) == elementSearch
            }
        let selected = elements.first { $0.z == selectedElementZ } ?? elements.first

        return HStack(alignment: .top, spacing: 18) {
            VStack(alignment: .leading, spacing: 10) {
                TextField("搜索原子序数 / 符号 / 中文名", text: $elementSearch)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 280)
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 8), spacing: 6) {
                        ForEach(filtered) { el in
                            let active = el.z == selectedElementZ
                            Button { selectedElementZ = el.z } label: {
                                VStack(spacing: 1) {
                                    Text("\(el.z)").font(SeptemFonts.mono(9)).foregroundStyle(SeptemPalette.muted)
                                    Text(el.symbol).font(SeptemFonts.mono(13, weight: .bold)).foregroundStyle(active ? chem.deep : SeptemPalette.ink)
                                    Text(el.zh).font(SeptemFonts.ui(10)).foregroundStyle(SeptemPalette.ink2)
                                }
                                .frame(maxWidth: .infinity).padding(.vertical, 6)
                                .background(active ? chem.tint : SeptemPalette.panel)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(active ? chem.main : SeptemPalette.border, lineWidth: active ? 1.5 : 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxHeight: 380)
            }

            if let el = selected {
                PaperCard(padding: 18, background: chem.tint, borderColor: chem.main.opacity(0.35)) {
                    VStack(spacing: 12) {
                        Text("\(el.z) · \(el.symbol) · \(el.zh)").font(SeptemFonts.ui(18, weight: .semibold)).foregroundStyle(chem.deep)
                        Text(el.en).font(SeptemFonts.ui(12.5)).foregroundStyle(SeptemPalette.muted)
                        Text(String(format: "相对原子质量: %.2f", el.mass)).font(SeptemFonts.mono(13)).foregroundStyle(SeptemPalette.ink)
                        Canvas { ctx, size in
                            let cx = size.width / 2, cy = size.height / 2
                            ctx.fill(Path(ellipseIn: CGRect(x: cx - 14, y: cy - 14, width: 28, height: 28)), with: .color(chem.main))
                            ctx.draw(Text("+\(el.z)").font(SeptemFonts.mono(10, weight: .bold)).foregroundStyle(SeptemPalette.ink), at: CGPoint(x: cx, y: cy))
                            for (idx, count) in el.shells.enumerated() {
                                let r = CGFloat(26 + idx * 16)
                                ctx.stroke(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(chem.deep.opacity(0.35)), lineWidth: 1)
                                for e in 0..<min(count, 18) {
                                    let ang = Double(e) / Double(max(min(count, 18), 1)) * 2 * .pi
                                    let ex = cx + cos(ang) * r
                                    let ey = cy + sin(ang) * r
                                    ctx.fill(Path(ellipseIn: CGRect(x: ex - 3, y: ey - 3, width: 6, height: 6)), with: .color(chem.deep))
                                }
                            }
                        }
                        .frame(width: 220, height: 190)
                        Text("电子层排布: \(el.shells.map(String.init).joined(separator: ", "))")
                            .font(SeptemFonts.mono(12)).foregroundStyle(SeptemPalette.ink2)
                    }
                }
                .frame(width: 260)
            }
        }
    }

    // MARK: - 3D Molecule Viewer

    private var moleculeView: some View {
        let mol = molecules.indices.contains(selectedMolIndex) ? molecules[selectedMolIndex] : molecules.first
        return HStack(alignment: .top, spacing: 20) {
            Canvas { ctx, size in
                guard let mol else { return }
                let cx = size.width / 2, cy = size.height / 2
                let scale: Double = 110
                func project(_ a: MoleculeAtom) -> (CGPoint, Double) {
                    let x1 = a.x * cos(yaw) + a.z * sin(yaw)
                    let z1 = -a.x * sin(yaw) + a.z * cos(yaw)
                    let y2 = a.y * cos(pitch) - z1 * sin(pitch)
                    let z2 = a.y * sin(pitch) + z1 * cos(pitch)
                    return (CGPoint(x: cx + x1 * scale, y: cy - y2 * scale), z2)
                }
                let pts = mol.atoms.map(project)
                for b in mol.bonds where b.count == 2 && b[0] < pts.count && b[1] < pts.count {
                    var line = Path()
                    line.move(to: pts[b[0]].0); line.addLine(to: pts[b[1]].0)
                    ctx.stroke(line, with: .color(Color.white.opacity(0.6)), lineWidth: 3)
                }
                let order = pts.indices.sorted { pts[$0].1 < pts[$1].1 }
                for idx in order {
                    let atom = mol.atoms[idx]
                    let pt = pts[idx].0
                    let r: CGFloat = atom.el == "H" ? 16 : 24
                    let col: Color = {
                        switch atom.el {
                        case "O": return Color(hex: "#D98590")
                        case "C": return Color(hex: "#6B7079")
                        case "N": return Color(hex: "#6F94D9")
                        case "Cl": return Color(hex: "#7DB591")
                        default: return Color(hex: "#EAE8E3")
                        }
                    }()
                    ctx.fill(Path(ellipseIn: CGRect(x: pt.x - r, y: pt.y - r, width: r * 2, height: r * 2)), with: .color(col))
                    ctx.draw(Text(atom.el).font(SeptemFonts.mono(13, weight: .bold)).foregroundStyle(SeptemPalette.ink), at: pt)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 380)
            .background(SeptemPalette.labCanvas)
            .clipShape(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: SeptemRadius.card, style: .continuous).stroke(SeptemPalette.labCanvasBorder, lineWidth: 1))
            .gesture(
                DragGesture().onChanged { g in
                    yaw += Double(g.translation.width) * 0.002
                    pitch += Double(g.translation.height) * 0.002
                }
            )

            PaperCard(padding: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel("拖拽左侧画布旋转 3D 模型")
                    ForEach(Array(molecules.enumerated()), id: \.offset) { idx, m in
                        FilterCapsuleButton(title: m.name, isSelected: idx == selectedMolIndex, subject: chem) {
                            selectedMolIndex = idx
                        }
                    }
                    if let mol {
                        Divider()
                        Text("构型：\(mol.geometry)").font(SeptemFonts.ui(13, weight: .medium)).foregroundStyle(chem.deep)
                    }
                }
            }
            .frame(width: 240)
        }
    }
}
