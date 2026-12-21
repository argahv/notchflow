import SwiftUI

/// Layout constants shared by the size contracts and the views that honor them. Views fix these
/// heights, so a contract computed from data matches what is drawn.
enum Metrics {
    static let statusWing = 58.0
    static let glanceWing = 118.0
    /// Quick access: three shortcuts under the notch.
    static let quickWing = 40.0
    static let quickHeight = 54.0
    /// Split island: two regions of about 230 pt each.
    static let splitWing = 150.0
    /// Each side of the band holds four 26 pt dock controls plus the ear: 142 pt, with slack.
    static let dockWing = 146.0
    static let workspaceWidth = 500.0
    static let glanceHeight = 64.0
    static let stackLayer = 5.0
    static let codeLine = 15.0
    static let agentRow = 19.0
    static let agentColumnTitle = 16.0
    static let sectionHeader = 16.0
    static let filterBar = 26.0
    static let pad = 14.0
    static let gap = 8.0
    static let header = 28.0
    static let emptyRow = 58.0
    static let activityRow = 52.0
    static let timerStrip = 40.0
    static let tile = 60.0
    static let noteRow = 48.0
    static let searchField = 30.0
    static let todoRow = 30.0
    static let field = 30.0
    static let fileTile = 96.0
    static let dropZone = 64.0
    /// Portal: the swell beside a nearby drag, the target, the opening, and a drop's result.
    static let portalAwareWing = 30.0
    static let portalAwareDepth = 14.0
    static let portalTarget = 56.0
    static let portalOpening = 88.0
    static let portalResult = 52.0
    /// Screenshot Magnet: the arrival preview, the text result, and the annotation editor.
    static let captureGlance = 112.0
    static let captureTextArea = 196.0
    static let annotateWidth = 700.0
    static let annotateToolbar = 30.0
    static let annotateMaxCanvas = 330.0
    /// Notch Actions: a drop's result with its actions, the surface's width, the item's line, the
    /// action grid, and each kind of result.
    static let resultActionsWing = 190.0
    static let actionsWidth = 600.0
    static let actionColumns = 3
    static let actionContext = 40.0
    static let actionRow = 30.0
    static let actionProcessing = 44.0
    static let actionFailed = 48.0
    static let actionText = 110.0
    static let actionDetail = 20.0
    static let actionCreated = 48.0
    static let actionNote = 40.0
    /// Time Travel's row of moments.
    static let timelineStage = 82.0
    /// Sound Island's glance.
    static let soundGlance = 76.0
    /// A suggestion: 11 pt above and below a 44 pt row; "Why?" adds a gap and two lines of reason.
    static let suggestionGlance = 66.0
    static let suggestionWhy = 38.0
    /// Room for the text beside two action pills, "Why?" and dismiss.
    static let suggestionWing = 176.0
    /// The Workflows row under the actions, when a chain fits the items.
    static let chainRow = 26.0
    /// Agent Rescue: the line saying nothing is sent, and the editable brief.
    static let handoffNote = 32.0
    static let handoffEditor = 190.0
    /// A one-time discovery tip under the quick-access shortcuts.
    static let hintRow = 18.0
    static let historyRow = 44.0
    static let historyGroup = 24.0
    static let commandRow = 32.0
    static let eventRow = 42.0
    static let reminderRow = 28.0
    static let sectionLabel = 20.0
    static let appTile = 72.0
    static let appsPerRow = 5
    static let tilesPerRow = 5
    static let clipRow = 40.0
    static let maxClipRows = 6
    static let deviceRow = 34.0
    static let metricRow = 28.0
    static let filesPerRow = 5
    static let maxNoteRows = 5
    static let maxTodoRows = 8
    static let maxCommandRows = 7
}

/// Converts the presentation snapshot plus live data into a size contract, then lets the core
/// geometry engine resolve it against the display. Pure apart from reading model data.
@MainActor enum SurfaceLayout {
    static func form(for snapshot: PresentationSnapshot, model: AppModel, previous: SurfaceForm?) -> SurfaceForm {
        let display = model.geometry
        let prior = previous.map { SurfaceSize(width: Double($0.size.width), height: Double($0.size.height)) }
        func resolve(_ contract: SizeContract, wing: Double, ear: CGFloat, corner: CGFloat, inset: CGFloat = 0) -> SurfaceForm {
            let size = SurfaceGeometryEngine.resolve(contract, display: display, wing: wing, previous: prior)
            return SurfaceForm(size: CGSize(width: size.width, height: size.height), ear: ear, corner: corner, inset: inset)
        }
        let hardware = CGFloat(display.notchCorner)
        if snapshot.interaction.presentation != .expanded {
            // The portal reshapes the resting or previewing notch around a drag and its drop.
            switch snapshot.interaction.portal {
            case .closed: break
            case .aware:
                // A drag nearby: the silhouette swells a little past whatever the band shows.
                let wing = (model.hasBandStatus ? Metrics.statusWing : Metrics.portalAwareWing) + 8
                return resolve(.content(width: display.notchWidth + 2 * wing, height: Metrics.portalAwareDepth, maxHeight: 40),
                               wing: wing, ear: 8, corner: hardware + 5)
            case .attracted:
                return resolve(.content(width: display.notchWidth + 2 * Metrics.glanceWing, height: Metrics.portalTarget),
                               wing: Metrics.glanceWing, ear: 10, corner: 22)
            case .open, .receiving:
                return resolve(.content(width: display.notchWidth + 2 * Metrics.splitWing, height: Metrics.portalOpening),
                               wing: Metrics.splitWing, ear: 12, corner: 26)
            case .absorbing, .failed:
                // A result that offers actions needs room for them beside its title.
                let wing = (model.portalResult?.actions.isEmpty ?? true) ? Metrics.glanceWing : Metrics.resultActionsWing
                return resolve(.content(width: display.notchWidth + 2 * wing, height: Metrics.portalResult),
                               wing: wing, ear: 10, corner: 22)
            }
        }
        switch snapshot.interaction.presentation {
        case .collapsed:
            let status = model.hasBandStatus
            let aware = snapshot.interaction.awareness == .pointer
            let wing = status ? Metrics.statusWing : 0
            // With nothing to show, the surface is the hardware notch, drawn a point inside it so it
            // disappears into the housing. Hover stretches the lower edge slightly; a status widens it.
            return resolve(.content(width: display.notchWidth + 2 * wing + (aware ? 16 : 0), height: aware ? 5 : 0, maxHeight: 40),
                           wing: wing, ear: status || aware ? 6 : 3, corner: status || aware ? hardware + 3 : hardware,
                           inset: status || aware ? 0 : 1)
        case .preview:
            // Each preview layout has its own compact size; widths are fixed per layout (never measured
            // from text), so there is no layout feedback loop and no horizontal jitter.
            switch model.glanceLead {
            case .quickAccess:
                // One line under the shortcuts at most: the drop tip, or else which work mode they're for.
                let hint = model.preferences.portalEnabled && !model.preferences.portalHintSeen || model.showsModeLine
                return resolve(.content(width: display.notchWidth + 2 * Metrics.quickWing + (hint ? 40 : 0),
                                        height: Metrics.quickHeight + (hint ? Metrics.hintRow + 6 : 0)),
                               wing: Metrics.quickWing, ear: 8, corner: 18)
            case .split:
                return resolve(.content(width: display.notchWidth + 2 * Metrics.splitWing, height: Metrics.glanceHeight),
                               wing: Metrics.splitWing, ear: 10, corner: 22)
            case .notification(let record) where model.celebration?.lead == record.id:
                // Mission Complete widens the glance a little for the result and its next step.
                return resolve(.content(width: display.notchWidth + 2 * Metrics.splitWing, height: Metrics.glanceHeight),
                               wing: Metrics.splitWing, ear: 10, corner: 22)
            case .sound:
                return resolve(.content(width: display.notchWidth + 2 * Metrics.splitWing, height: Metrics.soundGlance),
                               wing: Metrics.splitWing, ear: 10, corner: 22)
            case .capture:
                return resolve(.content(width: display.notchWidth + 2 * Metrics.splitWing, height: Metrics.captureGlance),
                               wing: Metrics.splitWing, ear: 12, corner: 24)
            case .suggestion:
                // Opening "Why?" deepens the same shape rather than adding a panel.
                let why = model.suggestionWhy && model.suggestionResult == nil ? Metrics.suggestionWhy : 0
                return resolve(.content(width: display.notchWidth + 2 * Metrics.suggestionWing, height: Metrics.suggestionGlance + why),
                               wing: Metrics.suggestionWing, ear: 10, corner: 22)
            default:
                let depth = Double(model.glanceStackDepth)
                return resolve(.content(width: display.notchWidth + 2 * Metrics.glanceWing,
                                        height: Metrics.glanceHeight + (depth > 0 ? Metrics.stackLayer * depth + 4 : 0)),
                               wing: Metrics.glanceWing, ear: 10, corner: 22)
            }
        case .expanded:
            // Annotating needs room for the image; everything else keeps the workspace's width.
            let annotating = snapshot.route == .capture(.annotate)
            let width = annotating ? annotationWidth(display)
                : snapshot.route == .actions ? min(Metrics.actionsWidth, display.width - 2 * SurfaceGeometryEngine.screenMargin)
                : workspaceWidth(display)
            return resolve(.content(width: width, height: workspaceHeight(snapshot, model), minHeight: 56, maxHeight: annotating ? 540 : 420),
                           wing: Metrics.dockWing, ear: 14, corner: 28)
        }
    }

    static func annotationWidth(_ display: DisplayGeometry) -> Double {
        min(Metrics.annotateWidth, display.width - 2 * SurfaceGeometryEngine.screenMargin)
    }
    /// The image area in the annotation editor: as wide as the surface allows, as tall as the image's
    /// shape asks, within a ceiling. Shared by the size contract and the view.
    static func annotationCanvas(_ display: DisplayGeometry, ear: Double, aspect: Double) -> CGSize {
        let width = annotationWidth(display) - 2 * ear - 2 * Metrics.pad
        let height = min(Metrics.annotateMaxCanvas, width / max(0.2, aspect))
        return CGSize(width: min(width, height * max(0.2, aspect)), height: height)
    }

    static func workspaceHeight(_ snapshot: PresentationSnapshot, _ model: AppModel) -> Double {
        if model.preferences.privacy { return 124 }
        // A status message sits above the content; it adds its own row instead of overlapping.
        return contentHeight(snapshot, model) + (model.message == nil ? 0 : 40)
    }

    static func contentHeight(_ snapshot: PresentationSnapshot, _ model: AppModel) -> Double {
        let pad = Metrics.pad
        switch snapshot.route {
        case .activity(let detail):
            let sections = model.activitySections(detail: detail)
            let rows = sections.flatMap(\.rows)
            var height = 10.0 + Metrics.filterBar + Metrics.gap
            height += rows.isEmpty ? Metrics.emptyRow : stack(rows.count, Metrics.activityRow)
            height += Double(sections.filter { $0.title != nil }.count) * (Metrics.sectionHeader + Metrics.gap)
            if let detail, let record = rows.first(where: { $0.id == detail }) { height += detailHeight(record, model: model) }
            return height + 12 + Metrics.timerStrip + pad
        case .music:
            return pad + (model.preferences.mediaEnabled ? 64 + (model.media.error == nil ? 0 : 20) : Metrics.emptyRow) + pad
        case .shelf:
            let files = model.shelfCount
            var height = pad
            if files == 0 {
                height += Metrics.dropZone + Metrics.gap + 16
            } else {
                let rows = min(2, (files + Metrics.filesPerRow - 1) / Metrics.filesPerRow)
                height += Metrics.header + Metrics.gap + stack(rows, Metrics.fileTile)
                if model.dropTargeted { height += Metrics.gap + Metrics.dropZone }
            }
            if !model.shelf.removed.isEmpty || model.shelf.error != nil { height += Metrics.gap + 26 }
            return height + pad
        case .tools(nil):
            return pad + stack((Tool.allCases.count + Metrics.tilesPerRow - 1) / Metrics.tilesPerRow, Metrics.tile) + pad
        case .tools(let tool?):
            return pad + Metrics.header + 10 + toolHeight(tool, snapshot, model) + pad
        case .history(let detail):
            let groups = HistoryGrouping.groups(model.queue.records)
            guard !groups.isEmpty else { return pad + Metrics.emptyRow + pad }
            var height = pad
            for group in groups { height += Metrics.historyGroup + Double(group.records.count) * Metrics.historyRow }
            if let detail, let record = model.queue.records.first(where: { $0.id == detail }) { height += detailHeight(record) }
            return height + 8 + 28 + pad
        case .command:
            let rows = max(1, min(Metrics.maxCommandRows, model.commandResults.count))
            return pad + Metrics.field + Metrics.gap + Double(rows) * Metrics.commandRow + pad
        case .capture(.text):
            return pad + Metrics.header + Metrics.gap + Metrics.captureTextArea + pad
        case .capture(.annotate):
            let canvas = annotationCanvas(model.geometry, ear: 14, aspect: Double(model.capture?.aspect ?? 1.6))
            return pad + Metrics.header + Metrics.gap + Metrics.annotateToolbar + Metrics.gap + canvas.height
                + Metrics.gap + Metrics.annotateToolbar + pad
        case .actions:
            guard let context = model.actionContext else { return pad + Metrics.emptyRow + pad }
            let count = ActionRegistry.actions(for: context).count
            let rows = (count + Metrics.actionColumns - 1) / Metrics.actionColumns
            var height = pad + Metrics.header + Metrics.gap + Metrics.actionContext + Metrics.gap
            height += count == 0 ? Metrics.emptyRow : stack(rows, Metrics.actionRow, gap: 6)
            if !model.actionChains.isEmpty { height += Metrics.gap + Metrics.chainRow }
            return height + actionResultHeight(model.actionRun.phase) + pad
        case .handoff:
            return pad + Metrics.header + Metrics.gap + Metrics.handoffNote + Metrics.gap + Metrics.handoffEditor + Metrics.gap + 26 + pad
        case .timeline:
            return pad + Metrics.header + Metrics.gap
                + (model.timeline.isEmpty ? Metrics.emptyRow : Metrics.timelineStage + Metrics.gap + 26) + pad
        }
    }

    static func actionResultHeight(_ phase: ActionRun.Phase) -> Double {
        switch phase {
        case .available: return 0
        case .processing: return Metrics.gap + Metrics.actionProcessing
        case .failed: return Metrics.gap + Metrics.actionFailed
        case .completed(_, let outcome):
            switch outcome {
            case .text(let text) where text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty: return Metrics.gap + Metrics.actionNote
            case .text: return Metrics.gap + Metrics.actionText + 6 + 26
            case .details(let details): return Metrics.gap + Double(details.count) * (Metrics.actionDetail + 4) + 12
            case .created: return Metrics.gap + Metrics.actionCreated
            case .done: return Metrics.gap + Metrics.actionNote
            }
        }
    }

    static func toolHeight(_ tool: Tool, _ snapshot: PresentationSnapshot, _ model: AppModel) -> Double {
        switch tool {
        case .notes:
            if let id = snapshot.openNoteID { return editorHeight(model.note(id)?.text ?? "") + 22 }
            let count = model.noteCount
            guard count > 0 else { return Metrics.emptyRow }
            return (NoteSearch.isAvailable(count: count) ? Metrics.searchField + Metrics.gap : 0) + stack(max(1, min(model.matchingNoteCount, Metrics.maxNoteRows)), Metrics.noteRow, gap: 6)
        case .todos:
            let (total, completed) = model.todoCounts
            let list = total == 0 ? 22 : stack(min(total, Metrics.maxTodoRows), Metrics.todoRow, gap: 2)
            return Metrics.field + Metrics.gap + list + (completed > 0 ? 28 : 0)
        case .calendar:
            guard model.calendar.connected else { return Metrics.emptyRow }
            let events = model.calendar.events.count, reminders = model.calendar.reminders.count
            if events + reminders == 0 { return 40 }
            var height = 0.0
            if events > 0 { height += Metrics.sectionLabel + Double(min(events, 4)) * Metrics.eventRow }
            if reminders > 0 { height += (events > 0 ? Metrics.gap : 0) + Metrics.sectionLabel + Double(min(reminders, 5)) * Metrics.reminderRow }
            return height
        case .mirror:
            return model.camera.running ? 210 + Metrics.gap + 26 : Metrics.emptyRow
        case .apps:
            let count = model.quickApps.count
            guard count > 0 else { return Metrics.emptyRow }
            return stack((count + Metrics.appsPerRow - 1) / Metrics.appsPerRow, Metrics.appTile)
        case .timer:
            return 84
        case .shortcuts:
            return 88
        case .clipboard:
            guard model.clipboard.enabled else { return Metrics.emptyRow + Metrics.gap + 26 }
            let count = model.clipboard.items.count
            let list = count == 0 ? 40 : stack(min(count, Metrics.maxClipRows), Metrics.clipRow, gap: 4)
            return list + (model.clipboard.skipped > 0 || count > 0 ? Metrics.gap + 20 : 0)
        case .sound:
            return stack(max(1, min(model.audioOutputs.count, 6)), Metrics.deviceRow, gap: 4)
        case .system:
            return stack(4, Metrics.metricRow, gap: 4)
        }
    }

    /// Inline detail under an activity or history row: summary (up to four lines) and actions.
    static func detailHeight(_ record: ActivityRecord, model: AppModel? = nil) -> Double {
        let summary = record.event.summary ?? ""
        let lines = summary.isEmpty ? 0 : min(4, Int((Double(summary.count) / 62).rounded(.up)))
        let request = record.actionableRequest().map { requestHeight($0) + 10 } ?? 0
        var agent = 0.0
        if record.event.agent != nil, let model {
            let steps = Double(max(1, model.agentSteps[record.id]?.count ?? 0))
            let facts = Double(agentFacts(record, model: model).count)
            let column = { (rows: Double) in Metrics.agentColumnTitle + rows * Metrics.agentRow }
            agent = (agentTwoColumns(model) ? max(column(steps), column(facts)) : column(steps) + 10 + column(facts)) + 10
        }
        return request + agent + Double(lines) * 16 + 10 + 26 + 12
    }

    /// Split mode needs both regions at full size; narrower displays get the single preview.
    static func splitFits(_ display: DisplayGeometry) -> Bool {
        display.notchWidth + 2 * Metrics.splitWing <= display.width - 2 * SurfaceGeometryEngine.screenMargin
    }

    /// Two columns once the workspace leaves room for both (about 200 pt each).
    @MainActor static func agentTwoColumns(_ model: AppModel) -> Bool { workspaceWidth(model.geometry) >= 480 }

    /// The open workspace's width on this display (the same rule the expanded form uses).
    static func workspaceWidth(_ display: DisplayGeometry) -> Double {
        min(max(Metrics.workspaceWidth, display.notchWidth + 2 * Metrics.dockWing), display.width - 2 * SurfaceGeometryEngine.screenMargin)
    }

    /// What a session is, from fields its hook events carry.
    @MainActor static func agentFacts(_ record: ActivityRecord, model: AppModel) -> [(String, String)] {
        let event = record.event
        var facts: [(String, String)] = []
        if let project = event.project { facts.append(("Project", project)) }
        if let branch = event.branch { facts.append(("Branch", branch)) }
        if let repository = event.agent?.repository { facts.append(("Repository", repository)) }
        if let host = model.host(for: record) { facts.append(("App", host.name)) }
        if let first = record.firstSeen { facts.append(("Started", first.formatted(date: .omitted, time: .shortened))) }
        return facts
    }

    /// The permission prompt: header, the command or path being authorized, and the answers.
    static func requestHeight(_ request: ActivityRequest) -> Double {
        let lines = requestLines(request.detail)
        return 10 + 18 + 8 + (lines > 0 ? Double(lines) * Metrics.codeLine + 16 + 8 : 0) + 26 + 10
    }
    static func requestLines(_ detail: String?) -> Int {
        guard let detail, !detail.isEmpty else { return 0 }
        return min(3, Int((Double(detail.count) / 56).rounded(.up)))
    }

    /// The note editor grows two lines at a time, between a compact and a focused height; beyond
    /// that the text scrolls inside it.
    static func editorHeight(_ text: String) -> Double {
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
            .reduce(0) { $0 + max(1, Int((Double($1.count) / 58).rounded(.up))) }
        let raw = Double(lines) * 17 + 20
        return min(272, max(136, (raw / 34).rounded(.up) * 34))
    }

    private static func stack(_ count: Int, _ height: Double, gap: Double = Metrics.gap) -> Double {
        count <= 0 ? 0 : Double(count) * height + Double(count - 1) * gap
    }
}

/// History grouped by day for the timeline and its size contract.
enum HistoryGrouping {
    struct Group: Identifiable { let id: String; let title: String; let records: [ActivityRecord] }
    static func groups(_ records: [ActivityRecord], now: Date = Date(), calendar: Calendar = .current) -> [Group] {
        let sorted = records.sorted { $0.event.timestamp > $1.event.timestamp }
        var order: [String] = [], buckets: [String: [ActivityRecord]] = [:], titles: [String: String] = [:]
        for record in sorted {
            let day = calendar.startOfDay(for: record.event.timestamp)
            let key = String(Int(day.timeIntervalSince1970))
            if buckets[key] == nil {
                order.append(key)
                titles[key] = calendar.isDateInToday(day) ? "Today"
                    : calendar.isDateInYesterday(day) ? "Yesterday"
                    : day.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
            }
            buckets[key, default: []].append(record)
        }
        return order.map { Group(id: $0, title: titles[$0] ?? $0, records: buckets[$0] ?? []) }
    }
}
