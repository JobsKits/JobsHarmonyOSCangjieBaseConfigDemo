package ohos_app_cangjie_entry

import jobsdemocore.{CatalogEntry, searchCatalog}
import std.collection.{ArrayList, HashMap}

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

class DemoCatalog {
    private let items: HashMap<String, DemoItem>
    private let searchEntries: Array<CatalogEntry>

    init(groups: Array<DemoGroup>) {
        let byId = HashMap<String, DemoItem>()
        let entries = ArrayList<CatalogEntry>()
        for (group in groups) {
            for (item in group.entries) {
                addItem(byId, entries, item)
            }
        }
        items = byId
        searchEntries = entries.toArray()
    }

    func item(id: String): DemoItem {
        return items.get(id) ?? DemoItem(id, "功能详情", "", [])
    }

    func search(query: String): Array<CatalogEntry> {
        return searchCatalog(searchEntries, query)
    }
}

private func addItem(items: HashMap<String, DemoItem>, entries: ArrayList<CatalogEntry>, item: DemoItem): Unit {
    items.add(item.id, item)
    entries.add(CatalogEntry(item.id, item.title, item.subtitle))
    for (child in item.children) {
        addItem(items, entries, child)
    }
}
