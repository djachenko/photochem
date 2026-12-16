nonisolated enum CoreError: Error, Equatable {
    case unsupportedSchemaVersion(Int)
    case malformedJSON(String)
    case validationFailed(rule: ConfigValidationRule, detail: String)
    case capacityExceeded(mileage: Int, films: Int, capacity: Int)
    case invalidFilmCount(Int)
}

/// Requirements for a single process configuration, enforced by ConfigParser.
nonisolated enum ConfigValidationRule: Equatable {
    /// Film capacity and shelf life must both be at least one.
    case positiveCapacityAndShelfLife
    /// A process must contain at least one stage.
    case nonEmptyStages
    /// Stage identifiers must be unique within a process.
    case uniqueStageIDs
    /// A stage must define exactly one of time and time_by_film.
    case exactlyOneTiming
    /// Stage times must use the M:SS format.
    case validTimeFormat
    /// Each film range must start at one or later and end at or after its start.
    case validFilmRange
    /// Film ranges must cover 1 through capacity without gaps or overlaps.
    case contiguousFilmRanges
    /// A stage's pre-alert duration, if provided, must be at least one second.
    case positiveStagePreAlert
    /// A process's pre-alert duration, if provided, must be at least one second.
    case positiveProcessPreAlert
}
