package jobsdemocore

import std.collection.ArrayList
import std.unicode.*

public class CatalogEntry {
    public let id: String
    public let title: String
    public let subtitle: String
    public let originalTitle: String
    public let originalSubtitle: String

    public init(id: String, title: String, subtitle: String) {
        this(id, title, subtitle, title, subtitle)
    }

    public init(id: String, title: String, subtitle: String, originalTitle: String, originalSubtitle: String) {
        this.id = id
        this.title = title
        this.subtitle = subtitle
        this.originalTitle = originalTitle
        this.originalSubtitle = originalSubtitle
    }
}

public func searchCatalog(items: Array<CatalogEntry>, query: String): Array<CatalogEntry> {
    let term = query.trim().toLower()
    if (term.isEmpty()) {
        return []
    }

    let exactMatches = ArrayList<CatalogEntry>()
    let partialMatches = ArrayList<CatalogEntry>()
    for (entry in items) {
        let id = entry.id.toLower()
        if (id == term) {
            exactMatches.add(entry)
        } else if (id.contains(term) || entry.title.toLower().contains(term) ||
            entry.subtitle.toLower().contains(term) || entry.originalTitle.toLower().contains(term) ||
            entry.originalSubtitle.toLower().contains(term)) {
            partialMatches.add(entry)
        }
    }

    exactMatches.add(all: partialMatches)
    return exactMatches.toArray()
}
