import SwiftUI
import SeptemCore
import SeptemDesign

public struct MindMapView: View {
    public let payload: VisualPayload
    public let subjectColor: SubjectColorSet

    @State private var collapsedIds: Set<String> = []
    @State private var selectedNode: MindMapNode? = nil

    public init(payload: VisualPayload, subjectColor: SubjectColorSet) {
        self.payload = payload
        self.subjectColor = subjectColor
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let root = payload.rootNode {
                HStack(spacing: 8) {
                    Text("点击节点查看细节，点箭头折叠/展开分支")
                        .font(SeptemFonts.ui(12))
                        .foregroundStyle(SeptemPalette.muted)
                    Spacer()
                    Button("全部展开") { collapsedIds.removeAll() }
                        .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                    Button("收起二级") {
                        let firstLevel = (root.children ?? []).map(\.id)
                        collapsedIds = Set(firstLevel)
                    }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .center, spacing: 18) {
                            // Root node
                            Button {
                                selectedNode = root
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    if let badge = root.badge {
                                        Text(badge)
                                            .font(SeptemFonts.ui(10.5, weight: .semibold))
                                            .foregroundStyle(subjectColor.deep)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 2)
                                            .background(SeptemPalette.panel)
                                            .clipShape(Capsule())
                                    }
                                    Text(root.title)
                                        .font(SeptemFonts.ui(15, weight: .semibold))
                                        .foregroundStyle(SeptemPalette.ink)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(subjectColor.main.opacity(0.32))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(subjectColor.main, lineWidth: 1.5)
                                )
                            }
                            .buttonStyle(.plain)

                            // Branches
                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(root.children ?? []) { branch in
                                    let isCollapsed = collapsedIds.contains(branch.id)
                                    let hasChildren = !(branch.children ?? []).isEmpty
                                    HStack(alignment: .center, spacing: 12) {
                                        Rectangle()
                                            .fill(subjectColor.main.opacity(0.65))
                                            .frame(width: 18, height: 1.5)

                                        HStack(spacing: 6) {
                                            if hasChildren {
                                                Button {
                                                    if isCollapsed { collapsedIds.remove(branch.id) }
                                                    else { collapsedIds.insert(branch.id) }
                                                } label: {
                                                    Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
                                                        .font(.system(size: 10, weight: .bold))
                                                        .foregroundStyle(subjectColor.deep)
                                                        .frame(width: 18, height: 18)
                                                        .background(subjectColor.tint)
                                                        .clipShape(Circle())
                                                }
                                                .buttonStyle(.plain)
                                            }
                                            Button {
                                                selectedNode = branch
                                            } label: {
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(branch.title)
                                                        .font(SeptemFonts.ui(13, weight: .semibold))
                                                        .foregroundStyle(SeptemPalette.ink)
                                                    if let note = branch.note {
                                                        Text(note)
                                                            .font(SeptemFonts.ui(11))
                                                            .foregroundStyle(SeptemPalette.muted)
                                                    }
                                                }
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(selectedNode?.id == branch.id ? subjectColor.tint : SeptemPalette.paper)
                                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                        .stroke(selectedNode?.id == branch.id ? subjectColor.main : SeptemPalette.border, lineWidth: 1)
                                                )
                                            }
                                            .buttonStyle(.plain)
                                        }

                                        if hasChildren && !isCollapsed {
                                            Rectangle()
                                                .fill(SeptemPalette.orbitLine)
                                                .frame(width: 14, height: 1.5)
                                            VStack(alignment: .leading, spacing: 6) {
                                                ForEach(branch.children ?? []) { leaf in
                                                    Button {
                                                        selectedNode = leaf
                                                    } label: {
                                                        HStack(spacing: 6) {
                                                            Circle()
                                                                .fill(subjectColor.main)
                                                                .frame(width: 5, height: 5)
                                                            Text(leaf.title)
                                                                .font(SeptemFonts.ui(12, weight: .medium))
                                                                .foregroundStyle(SeptemPalette.ink)
                                                            if let note = leaf.note {
                                                                Text("· \(note)")
                                                                    .font(SeptemFonts.ui(11.5))
                                                                    .foregroundStyle(SeptemPalette.muted)
                                                                    .lineLimit(1)
                                                            }
                                                        }
                                                        .padding(.horizontal, 10)
                                                        .padding(.vertical, 5)
                                                        .background(selectedNode?.id == leaf.id ? subjectColor.tint : SeptemPalette.panel2)
                                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                                        .overlay(
                                                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                                .stroke(selectedNode?.id == leaf.id ? subjectColor.main : SeptemPalette.border, lineWidth: 1)
                                                        )
                                                    }
                                                    .buttonStyle(.plain)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(14)
                    }
                }
                .background(SeptemPalette.paper)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(SeptemPalette.border, lineWidth: 1))

                if let node = selectedNode {
                    HStack(alignment: .top, spacing: 8) {
                        Text(node.title)
                            .font(SeptemFonts.ui(12.5, weight: .semibold))
                            .foregroundStyle(subjectColor.deep)
                        Text(node.note ?? "点击上级分支可折叠/展开其子要点。")
                            .font(SeptemFonts.ui(12.5))
                            .foregroundStyle(SeptemPalette.ink2)
                        Spacer()
                    }
                    .padding(10)
                    .background(subjectColor.tint.opacity(0.6))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
    }
}

public struct ConceptMapView: View {
    public let payload: VisualPayload
    public let subjectColor: SubjectColorSet

    @State private var selectedNodeId: String? = nil
    @State private var selectedEdgeId: String? = nil

    public init(payload: VisualPayload, subjectColor: SubjectColorSet) {
        self.payload = payload
        self.subjectColor = subjectColor
    }

    private var nodes: [ConceptNode] { payload.nodes ?? [] }
    private var edges: [ConceptEdge] { payload.edges ?? [] }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Legend
            HStack(spacing: 14) {
                edgeLegend("因果/推动", color: subjectColor.deep)
                edgeLegend("承袭/前置", color: SeptemPalette.info)
                edgeLegend("对立/叛变", color: SeptemPalette.error)
                Spacer()
                if selectedNodeId != nil || selectedEdgeId != nil {
                    Button("清除选中") {
                        selectedNodeId = nil
                        selectedEdgeId = nil
                    }
                    .buttonStyle(PaperSecondaryButtonStyle(compact: true))
                }
            }

            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(SeptemPalette.paper)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(SeptemPalette.border, lineWidth: 1)
                        )

                    // Directed arrows drawn on Canvas
                    Canvas { ctx, size in
                        let byId = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })
                        for edge in edges {
                            guard let src = byId[edge.from], let dst = byId[edge.to] else { continue }
                            let p1 = CGPoint(x: src.x * size.width, y: src.y * size.height)
                            let p2 = CGPoint(x: dst.x * size.width, y: dst.y * size.height)
                            let dx = p2.x - p1.x
                            let dy = p2.y - p1.y
                            let dist = max(hypot(dx, dy), 1)
                            let ux = dx / dist
                            let uy = dy / dist
                            let start = CGPoint(x: p1.x + ux * 46, y: p1.y + uy * 22)
                            let end = CGPoint(x: p2.x - ux * 52, y: p2.y - uy * 24)
                            let isHighlighted = selectedEdgeId == edge.id || selectedNodeId == edge.from || selectedNodeId == edge.to
                            let color = edgeColor(edge.kind)
                            var path = Path()
                            path.move(to: start)
                            path.addLine(to: end)
                            let dash: [CGFloat] = edge.kind == "contrast" ? [5, 4] : []
                            ctx.stroke(
                                path,
                                with: .color(color.opacity(isHighlighted ? 0.95 : 0.55)),
                                style: StrokeStyle(lineWidth: isHighlighted ? 2.6 : 1.7, lineCap: .round, dash: dash)
                            )
                            // Arrowhead
                            let arrowLen: CGFloat = 9
                            let angle = atan2(uy, ux)
                            var head = Path()
                            head.move(to: end)
                            head.addLine(to: CGPoint(x: end.x - arrowLen * cos(angle - 0.42), y: end.y - arrowLen * sin(angle - 0.42)))
                            head.addLine(to: CGPoint(x: end.x - arrowLen * cos(angle + 0.42), y: end.y - arrowLen * sin(angle + 0.42)))
                            head.closeSubpath()
                            ctx.fill(head, with: .color(color.opacity(isHighlighted ? 1.0 : 0.65)))
                        }
                    }

                    // Clickable edge relation pills
                    ForEach(edges) { edge in
                        if let src = nodes.first(where: { $0.id == edge.from }),
                           let dst = nodes.first(where: { $0.id == edge.to }) {
                            let mx = (src.x + dst.x) * 0.5 * w
                            let my = (src.y + dst.y) * 0.5 * h
                            let active = selectedEdgeId == edge.id
                            Button {
                                selectedEdgeId = edge.id
                                selectedNodeId = nil
                            } label: {
                                Text(edge.relation)
                                    .font(SeptemFonts.ui(10.5, weight: active ? .semibold : .medium))
                                    .foregroundStyle(active ? SeptemPalette.panel : edgeColor(edge.kind))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2.5)
                                    .background(active ? edgeColor(edge.kind) : SeptemPalette.panel)
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule().stroke(edgeColor(edge.kind).opacity(0.45), lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                            .position(x: mx, y: my)
                        }
                    }

                    // Interactive concept nodes
                    ForEach(nodes) { node in
                        let active = selectedNodeId == node.id
                        Button {
                            selectedNodeId = node.id
                            selectedEdgeId = nil
                        } label: {
                            VStack(spacing: 2) {
                                if let group = node.group {
                                    Text(group)
                                        .font(SeptemFonts.ui(9.5, weight: .semibold))
                                        .foregroundStyle(subjectColor.deep)
                                }
                                Text(node.label)
                                    .font(SeptemFonts.ui(12.5, weight: .semibold))
                                    .foregroundStyle(SeptemPalette.ink)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(active ? subjectColor.main.opacity(0.32) : SeptemPalette.panel)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .stroke(active ? subjectColor.deep : subjectColor.main.opacity(0.7), lineWidth: active ? 2 : 1.2)
                            )
                            .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
                        }
                        .buttonStyle(.plain)
                        .position(x: node.x * w, y: node.y * h)
                    }
                }
            }
            .frame(height: 290)

            // Detail strip
            if let nid = selectedNodeId, let node = nodes.first(where: { $0.id == nid }) {
                detailBox(title: "\(node.label)\(node.group.map { " · \($0)" } ?? "")", body: node.detail, tint: subjectColor.tint, accent: subjectColor.deep)
            } else if let eid = selectedEdgeId, let edge = edges.first(where: { $0.id == eid }) {
                let s = nodes.first(where: { $0.id == edge.from })?.label ?? edge.from
                let d = nodes.first(where: { $0.id == edge.to })?.label ?? edge.to
                detailBox(title: "\(s) → \(d)（\(edge.relation)）", body: edge.explanation, tint: edgeColor(edge.kind).opacity(0.1), accent: edgeColor(edge.kind))
            } else if let first = nodes.first {
                detailBox(title: "提示：点击任意节点或关系标签查看解析", body: "例如「\(first.label)」：\(first.detail)", tint: SeptemPalette.panel2, accent: SeptemPalette.muted)
            }
        }
    }

    private func edgeColor(_ kind: String?) -> Color {
        switch kind {
        case "contrast": return SeptemPalette.error
        case "prerequisite": return SeptemPalette.info
        case "compose": return SeptemPalette.success
        default: return subjectColor.deep
        }
    }

    private func edgeLegend(_ title: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Rectangle().fill(color).frame(width: 14, height: 2.5).clipShape(Capsule())
            Text(title).font(SeptemFonts.ui(11)).foregroundStyle(SeptemPalette.muted)
        }
    }

    private func detailBox(title: String, body: String, tint: Color, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(SeptemFonts.ui(12.5, weight: .semibold))
                .foregroundStyle(accent)
            Text(body)
                .font(SeptemFonts.ui(12.5))
                .foregroundStyle(SeptemPalette.ink2)
                .lineSpacing(3)
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
