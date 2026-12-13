@testable import PhotochemModule
import Testing

struct TimeCalculatorTests {
    private let process = DevelopmentProcess(
        id: "fixture",
        name: "Fixture",
        capacityFilms: 10,
        shelfLifeDays: 42,
        preAlertSeconds: nil,
        stages: [
            ProcessStage(
                id: "developer",
                name: "Проявитель",
                prepare: nil,
                tempC: nil,
                timing: .byFilm(ranges: [
                    FilmRange(films: 1...5, seconds: 195),
                    FilmRange(films: 6...8, seconds: 210),
                    FilmRange(films: 9...10, seconds: 225),
                ]),
                preAlertOverrideSeconds: nil
            ),
            ProcessStage(
                id: "blix",
                name: "Отбелка-фиксаж",
                prepare: nil,
                tempC: nil,
                timing: .byFilm(ranges: [
                    FilmRange(films: 1...6, seconds: 390),
                    FilmRange(films: 7...10, seconds: 480),
                ]),
                preAlertOverrideSeconds: nil
            ),
            ProcessStage(
                id: "wash",
                name: "Промывка",
                prepare: nil,
                tempC: nil,
                timing: .fixed(seconds: 180),
                preAlertOverrideSeconds: nil
            ),
        ]
    )

    @Test("Nominal first film")
    func nominalFirstFilm() throws {
        try #expect(seconds(mileage: 0, films: 1) == [195, 390, 180])
    }

    @Test("Fractional average rounds up")
    func fractionalAverageRoundsUp() throws {
        try #expect(seconds(mileage: 4, films: 2) == [205, 390, 180])
    }

    @Test("Whole average stays")
    func wholeAverageStays() throws {
        try #expect(seconds(mileage: 6, films: 3) == [215, 480, 180])
    }

    @Test("Fractional average rounds both ways")
    func fractionalAverageRoundsBothWays() throws {
        try #expect(seconds(mileage: 5, films: 5) == [215, 460, 180])
    }

    @Test("Last film of kit")
    func lastFilmOfKit() throws {
        try #expect(seconds(mileage: 9, films: 1) == [225, 480, 180])
    }

    @Test("Exceeding capacity throws")
    func exceedingCapacityThrows() {
        #expect(throws: CoreError.capacityExceeded(mileage: 9, films: 2, capacity: 10)) {
            try TimeCalculator.stageTimes(process: process, currentMileage: 9, filmsInTank: 2)
        }
    }

    @Test("Exhausted kit throws")
    func exhaustedKitThrows() {
        #expect(throws: CoreError.capacityExceeded(mileage: 10, films: 1, capacity: 10)) {
            try TimeCalculator.stageTimes(process: process, currentMileage: 10, filmsInTank: 1)
        }
    }

    @Test("Zero films throws")
    func zeroFilmsThrows() {
        #expect(throws: CoreError.invalidFilmCount(0)) {
            try TimeCalculator.stageTimes(process: process, currentMileage: 0, filmsInTank: 0)
        }
    }

    @Test("Negative mileage throws")
    func negativeMileageThrows() {
        #expect(throws: CoreError.invalidFilmCount(-1)) {
            try TimeCalculator.stageTimes(process: process, currentMileage: -1, filmsInTank: 1)
        }
    }
}

private extension TimeCalculatorTests {
    func seconds(mileage: Int, films: Int) throws -> [Int] {
        try TimeCalculator.stageTimes(process: process, currentMileage: mileage, filmsInTank: films)
            .map(\.seconds)
    }
}
