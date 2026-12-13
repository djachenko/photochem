import ActivityKit
import SwiftUI
import WidgetKit

public struct DevelopmentActivityWidget: Widget {
    public init() {}

    public var body: some WidgetConfiguration {
        ActivityConfiguration(for: DevelopmentActivityAttributes.self) { context in
            lockScreenView(context: context)
                .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    lockScreenView(context: context)
                }
            } compactLeading: {
                Text(verbatim: "\(context.state.stageIndex + 1)/\(context.attributes.totalStages)")
                    .background(.green)
            } compactTrailing: {
                countdown(context: context)
                    .background(.red)
            } minimal: {
                Text(verbatim: "\(context.state.stageIndex + 1)")
                    .background(.yellow)
            }
        }
    }
}

private extension DevelopmentActivityWidget {
    func lockScreenView(context: ActivityViewContext<DevelopmentActivityAttributes>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(context.attributes.processName)
                .font(.headline)
            Text(String(
                localized: .widgetStageProgress(
                    context.state.stageIndex + 1,
                    context.attributes.totalStages,
                    context.state.stageName
                )
            ))
                .font(.subheadline)
            countdown(context: context)
                .font(.system(size: 32, weight: .bold, design: .monospaced))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    func countdown(context: ActivityViewContext<DevelopmentActivityAttributes>) -> some View {
        if let endDate = context.state.endDate,
           context.state.phase == DevelopmentActivityPhase.running {
            Text(timerInterval: Date.now...endDate, countsDown: true)
        } else {
            Text(String(localized: .widgetPressStart))
        }
    }
}
