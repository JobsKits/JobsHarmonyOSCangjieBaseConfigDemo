package ohos_app_cangjie_entry

import jobsdemocore.{CatalogEntry, searchCatalog}
import std.collection.{ArrayList, HashMap, HashSet}
import std.unicode.*

class DemoItem {
    let id: String
    let title: String
    let subtitle: String
    let children: Array<DemoItem>

    init(id: String, title: String, subtitle: String, children: Array<DemoItem>) {
        this.id = id
        this.title = title
        this.subtitle = subtitle
        this.children = children
    }
}

class DemoGroup {
    let id: String
    let title: String
    let entries: Array<DemoItem>

    init(id: String, title: String, entries: Array<DemoItem>) {
        this.id = id
        this.title = title
        this.entries = entries
    }
}

class DemoSearchGroup {
    let number: Int64
    let group: DemoGroup
    let entries: Array<DemoItem>

    init(number: Int64, group: DemoGroup, entries: Array<DemoItem>) {
        this.number = number
        this.group = group
        this.entries = entries
    }
}

class DemoCatalog {
    private let groups: Array<DemoGroup>
    private let items: HashMap<String, DemoItem>
    private let icons: HashMap<String, String>
    private let searchEntries: Array<CatalogEntry>

    init(groups: Array<DemoGroup>) {
        this.groups = groups
        let byId = HashMap<String, DemoItem>()
        let byIcon = HashMap<String, String>()
        let entries = ArrayList<CatalogEntry>()
        for (group in groups) {
            for (item in group.entries) {
                addItem(byId, entries, item)
                addItemIcon(byIcon, group.id, item)
            }
        }
        items = byId
        icons = byIcon
        searchEntries = entries.toArray()
    }

    func item(id: String): DemoItem {
        return items.get(id) ?? DemoItem(id, "功能详情", "", [])
    }

    func contains(id: String): Bool {
        return items.get(id).isSome()
    }

    func icon(id: String): String {
        return icons.get(id) ?? "◇"
    }

    func matches(text: String, query: String): Bool {
        let term = query.trim().toLower()
        return !term.isEmpty() && text.toLower().contains(term)
    }

    func search(query: String): Array<DemoSearchGroup> {
        let matches = HashSet<String>()
        for (entry in searchCatalog(searchEntries, query)) {
            matches.add(entry.id)
        }

        let result = ArrayList<DemoSearchGroup>()
        for (index in 0..groups.size) {
            let group = groups[index]
            let entries = ArrayList<DemoItem>()
            let wholeGroup = searchCatalog([CatalogEntry(group.id, group.title, "")], query).size > 0
            if (wholeGroup) {
                entries.add(all: group.entries)
            } else {
                for (entry in group.entries) {
                    addMatches(entries, matches, entry)
                }
            }
            if (entries.size > 0) {
                result.add(DemoSearchGroup(index + 1, group, entries.toArray()))
            }
        }
        return result.toArray()
    }
}

private func addItemIcon(icons: HashMap<String, String>, group: String, item: DemoItem): Unit {
    let icon = match (item.id) {
        case "JobsMicroApplicationDemoVC" => "◇"
        case "JobsMultiSessionDemoVC" => "◎"
        case "JobsMPaaSDemoVC" => "♧"
        case "JobsSandboxDemoVC" => "◈"
        case "JobsPWADemoVC" => "✥"
        case _ => match (group) {
            case "database" => "▤"
            case "system-hardware" => "⚙"
            case "timers" => "◷"
            case "labels" | "text" => "Aa"
            case "networking" => "⇄"
            case "live-media" => "▷"
            case "feature-pages" => "▣"
            case "navigation" | "jx-segmented-view" => "⇥"
            case _ => "◇"
        }
    }
    icons.add(item.id, icon)
    for (child in item.children) {
        addItemIcon(icons, group, child)
    }
}

private func addMatches(result: ArrayList<DemoItem>, matches: HashSet<String>, item: DemoItem): Unit {
    if (matches.contains(item.id)) {
        result.add(item)
    }
    for (child in item.children) {
        addMatches(result, matches, child)
    }
}

private func addItem(items: HashMap<String, DemoItem>, entries: ArrayList<CatalogEntry>, item: DemoItem): Unit {
    items.add(item.id, item)
    entries.add(CatalogEntry(item.id, item.title, item.subtitle))
    for (child in item.children) {
        addItem(items, entries, child)
    }
}
