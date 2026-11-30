package jobsadvancedmessages

import std.collection.ArrayList

public class JobsMessageAction {
    public let title: String
    public let color: UInt32
    public let invoke: () -> Unit

    public init(title: String, color: UInt32, invoke: () -> Unit) {
        this.title = title
        this.color = color
        this.invoke = invoke
    }
}

public class JobsMessageItem {
    public let id: String
    public var title: String = ""
    public var subtitle: String = ""
    public var time: String = ""
    public var onTap: Option<() -> Unit> = None
    public var actions: Option<(JobsMessageItem) -> Array<JobsMessageAction>> = None

    public init(id: String) {
        this.id = id
    }

    public func byTitle(value: String): JobsMessageItem {
        this.title = value
        return this
    }

    public func bySubtitle(value: String): JobsMessageItem {
        this.subtitle = value
        return this
    }

    public func byTime(value: String): JobsMessageItem {
        this.time = value
        return this
    }

    public func byTap(action: () -> Unit): JobsMessageItem {
        this.onTap = Some(action)
        return this
    }

    public func bySwipeActions(make: (JobsMessageItem) -> Array<JobsMessageAction>): JobsMessageItem {
        this.actions = Some(make)
        return this
    }
}

public class JobsMessageConfig {
    public var items: Array<JobsMessageItem> = []
    public var allowsContextMenu: Bool = true
    public var gridColumns: Int64 = 2
    public var startsInGrid: Bool = false
    public var onDelete: Option<(Array<String>) -> Array<String>> = None

    public func byItems(value: Array<JobsMessageItem>): JobsMessageConfig {
        this.items = value
        return this
    }

    public func byAllowsContextMenu(value: Bool): JobsMessageConfig {
        this.allowsContextMenu = value
        return this
    }

    public func byGridColumns(value: Int64): JobsMessageConfig {
        this.gridColumns = if (value >= 1 && value <= 6) { value } else { 2 }
        return this
    }

    public func byStartsInGrid(value: Bool): JobsMessageConfig {
        this.startsInGrid = value
        return this
    }

    public func byOnDelete(action: (Array<String>) -> Array<String>): JobsMessageConfig {
        this.onDelete = Some(action)
        return this
    }
}

public func messageIDsContain(ids: Array<String>, target: String): Bool {
    for (id in ids) {
        if (id == target) {
            return true
        }
    }
    return false
}

public func toggledMessageID(ids: Array<String>, target: String): Array<String> {
    let output = ArrayList<String>()
    for (id in ids) {
        if (id != target) {
            output.add(id)
        }
    }
    if (ids.size == output.size) {
        output.add(target)
    }
    return output.toArray()
}

public func orderedMessages(items: Array<JobsMessageItem>, pinned: Array<String>, removed: Array<String>): Array<JobsMessageItem> {
    let leading = ArrayList<JobsMessageItem>()
    let rest = ArrayList<JobsMessageItem>()
    for (item in items) {
        if (messageIDsContain(removed, item.id)) {
            continue
        }
        if (messageIDsContain(pinned, item.id)) {
            leading.add(item)
        } else {
            rest.add(item)
        }
    }
    for (item in rest) {
        leading.add(item)
    }
    return leading.toArray()
}
