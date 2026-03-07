import SwiftUI
import Charts

struct AccuracyChartView: View {
    let captures: [Capture]

    private var stats: [ModelStatsService.ModelVersionStats] {
        ModelStatsService.computeStats(from: captures)
    }

    var body: some View {
        Group {
            if stats.isEmpty {
                ContentUnavailableView(
                    "No Data Yet",
                    systemImage: "chart.line.uptrend.xyaxis",
                    description: Text("Capture photos to start tracking model accuracy.")
                )
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        chartSection(
                            title: "Correction Rate",
                            subtitle: "Lower is better — fewer user overrides",
                            data: stats,
                            valueKey: \.correctionRate,
                            color: .orange,
                            format: { "\(Int($0 * 100))%" }
                        )

                        chartSection(
                            title: "Average Confidence",
                            subtitle: "Higher is better — model is more certain",
                            data: stats,
                            valueKey: \.averageConfidence,
                            color: .blue,
                            format: { "\(Int($0 * 100))%" }
                        )

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Details")
                                .font(.headline)

                            ForEach(stats, id: \.version) { stat in
                                HStack {
                                    Text("v\(stat.version)")
                                        .font(.subheadline.bold())
                                        .frame(width: 40, alignment: .leading)
                                    Text("\(stat.totalCaptures) captures")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    Text("\(stat.correctionCount) corrections")
                                        .font(.caption)
                                        .foregroundStyle(.orange)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Model Accuracy")
    }

    private func chartSection(
        title: String,
        subtitle: String,
        data: [ModelStatsService.ModelVersionStats],
        valueKey: KeyPath<ModelStatsService.ModelVersionStats, Double>,
        color: Color,
        format: @escaping (Double) -> String
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)

            Chart(data, id: \.version) { stat in
                BarMark(
                    x: .value("Version", "v\(stat.version)"),
                    y: .value(title, stat[keyPath: valueKey])
                )
                .foregroundStyle(color.gradient)
                .annotation(position: .top) {
                    Text(format(stat[keyPath: valueKey]))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .chartYScale(domain: 0...1)
            .frame(height: 180)
        }
    }
}
