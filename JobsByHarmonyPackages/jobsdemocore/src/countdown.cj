package jobsdemocore

private func remainingMillis(deadlineMillis: Int64, nowMillis: Int64): Int64 {
    if (deadlineMillis <= nowMillis) {
        return 0
    }
    return deadlineMillis - nowMillis
}

private func wholeSeconds(milliseconds: Int64): Int64 {
    let seconds = milliseconds / 1000
    if (milliseconds % 1000 == 0) {
        return seconds
    }
    return seconds + 1
}

public func remainingSeconds(deadlineMillis: Int64, nowMillis: Int64): Int64 {
    return wholeSeconds(remainingMillis(deadlineMillis, nowMillis))
}

public class Countdown {
    private let initialMillis: Int64
    private var pausedMillis: Int64
    private var deadline: ?Int64 = None

    public init() {
        this(7000)
    }

    public init(initialMillis: Int64) {
        if (initialMillis <= 0) {
            throw IllegalArgumentException("Countdown duration must be positive")
        }
        this.initialMillis = initialMillis
        this.pausedMillis = initialMillis
    }

    public func start(nowMillis: Int64): Unit {
        if (isRunning(nowMillis)) {
            return
        }
        let remaining = currentMillis(nowMillis)
        let duration = if (remaining == 0) { initialMillis } else { remaining }
        deadline = Some(nowMillis + duration)
    }

    public func pause(nowMillis: Int64): Unit {
        pausedMillis = currentMillis(nowMillis)
        deadline = None
    }

    public func reset(): Unit {
        deadline = None
        pausedMillis = initialMillis
    }

    public func isRunning(nowMillis: Int64): Bool {
        return match (deadline) {
            case Some(end) => end > nowMillis
            case None => false
        }
    }

    public func remainingSeconds(nowMillis: Int64): Int64 {
        return wholeSeconds(currentMillis(nowMillis))
    }

    private func currentMillis(nowMillis: Int64): Int64 {
        return match (deadline) {
            case Some(end) => remainingMillis(end, nowMillis)
            case None => pausedMillis
        }
    }
}
