import SwiftUI

struct ProcessSpecView: View {
    let process: DevelopmentProcess

    var body: some View {
        List {
            Section(String(localized: .processSpecKitSection)) {
                LabeledContent(
                    String(localized: .processSpecCapacity),
                    value: String(localized: .processSpecCapacityValue(process.capacityFilms))
                )
                LabeledContent(
                    String(localized: .processSpecShelfLife),
                    value: String(localized: .processSpecShelfLifeValue(process.shelfLifeDays))
                )
            }

            ForEach(process.stages) { stage in
                Section {
                    switch stage.timing {
                        case .fixed(let seconds):
                            LabeledContent(
                                String(localized: .processSpecTime),
                                value: TimeFormatting.format(seconds: seconds)
                            )
                        case .byFilm(let ranges):
                            ForEach(ranges, id: \.films) { range in
                                LabeledContent(filmsText(range), value: TimeFormatting.format(seconds: range.seconds))
                            }
                    }
                    if let tempC = stage.tempC {
                        LabeledContent(
                            String(localized: .processSpecTemperature),
                            value: String(
                                localized: .processSpecTemperatureValue(
                                    tempC.formatted(.number.precision(.fractionLength(1)))
                                )
                            )
                        )
                    }
                } header: {
                    Text(stage.name)
                } footer: {
                    if let prepare = stage.prepare {
                        Text(prepare)
                    }
                }
            }
        }
        .navigationTitle(process.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension ProcessSpecView {
    func filmsText(_ range: FilmRange) -> String {
        if range.films.count == 1 {
            String(localized: .processSpecFilm(range.films.lowerBound))
        } else {
            String(localized: .processSpecFilmRange(range.films.lowerBound, range.films.upperBound))
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        ProcessSpecView(process: PreviewEnvironment.process)
    }
}
#endif
