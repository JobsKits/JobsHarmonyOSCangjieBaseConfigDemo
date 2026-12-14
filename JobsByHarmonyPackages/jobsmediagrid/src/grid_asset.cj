package jobsmediagrid

import ohos.base.ResourceStr
import std.collection.ArrayList

public let jobsMediaGridCapacity: Int64 = 9

public enum JobsGridAssetKind {
    ImageAsset | AnimatedAsset | VideoAsset
}

public class JobsGridAsset {
    public let id: String
    public let source: ResourceStr
    public let kind: JobsGridAssetKind
    public let poster: ?ResourceStr

    public init(id: String, source: ResourceStr, kind: JobsGridAssetKind, poster!: ?ResourceStr = None) {
        this.id = id
        this.source = source
        this.kind = kind
        this.poster = poster
    }

    public func isVideo(): Bool {
        return match (this.kind) {
            case VideoAsset => true
            case _ => false
        }
    }
}

public func jobsGridAppend(items: Array<JobsGridAsset>, selected: Array<JobsGridAsset>): Array<JobsGridAsset> {
    let result = ArrayList<JobsGridAsset>()
    for (asset in items) {
        if (result.size < jobsMediaGridCapacity) {
            result.add(asset)
        }
    }
    for (asset in selected) {
        if (result.size >= jobsMediaGridCapacity) {
            break
        }
        var exists = false
        for (existing in result) {
            if (existing.id == asset.id) {
                exists = true
                break
            }
        }
        if (!exists) {
            result.add(asset)
        }
    }
    return result.toArray()
}

public func jobsGridMove(items: Array<JobsGridAsset>, from: Int64, to: Int64): Array<JobsGridAsset> {
    if (from < 0 || to < 0 || from >= items.size || to >= items.size || from == to) {
        return items
    }
    let result = ArrayList<JobsGridAsset>()
    for (index in 0..items.size) {
        if (index == to) {
            result.add(items[from])
        } else if (from < to && index >= from && index < to) {
            result.add(items[index + 1])
        } else if (from > to && index > to && index <= from) {
            result.add(items[index - 1])
        } else {
            result.add(items[index])
        }
    }
    return result.toArray()
}

public func jobsGridRemove(items: Array<JobsGridAsset>, index: Int64): Array<JobsGridAsset> {
    let result = ArrayList<JobsGridAsset>()
    for (position in 0..items.size) {
        if (position != index) {
            result.add(items[position])
        }
    }
    return result.toArray()
}
