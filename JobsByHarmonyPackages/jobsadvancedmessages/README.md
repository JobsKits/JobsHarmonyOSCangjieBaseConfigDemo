# Jobs 进阶消息

`jobsadvancedmessages` 是工程内的私有 CJPM 包。`jobsadvancedmessages.arkui.JobsAdvancedMessages` 可由宿主嵌入页面或用 ArkUI Sheet 展示。列表和网格共用一份稳定 ID 的数据。

```cangjie
import jobsadvancedmessages.{JobsMessageConfig, JobsMessageItem}
import jobsadvancedmessages.arkui.JobsAdvancedMessages

let config = JobsMessageConfig()
    .byItems([
        JobsMessageItem("system-1")
            .byTitle("系统消息")
            .bySubtitle("消息预览")
            .byTime("09:30")
    ])
    .byGridColumns(2)
```

- 在宿主的 ArkUI 构建函数中传入 `JobsAdvancedMessages(config: config)`。可通过 `listContent`、`gridContent`、`selectionIndicator` 传入对应的 `@Builder` 函数。
- 默认进入列表，可用 `byStartsInGrid(true)` 选择网格作为初始布局。
- `bySwipeActions` 替换消息的侧滑动作。留空即使用默认删除。长按菜单默认提供置顶和删除，可用 `byAllowsContextMenu(false)` 关闭。需要校验删除结果时，用 `byOnDelete` 返回宿主实际同意删除的 ID。
- 选区、置顶和移除记录由组件实例持有。演示退出后恢复样例数据。
