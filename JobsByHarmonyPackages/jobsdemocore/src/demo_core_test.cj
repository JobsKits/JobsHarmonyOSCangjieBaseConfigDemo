package jobsdemocore

@Test
class DemoCoreTests {
    @TestCase
    func searchesTheLocalizedAndOriginalCatalog(): Unit {
        let catalog = [
            CatalogEntry("JobsClockDemoVC", "时钟", "JobsCountdownDemoVC 的相关示例"),
            CatalogEntry("JobsCountdownDemoVC", "Compteur", "Échéance", "倒计时按钮", "7 秒后启用")
        ]

        let idResults = searchCatalog(catalog, "  jobscountdowndemovc  ")
        @Assert(idResults.size, 2)
        @Assert(idResults[0].id, "JobsCountdownDemoVC")
        @Assert(idResults[1].id, "JobsClockDemoVC")
        @Assert(searchCatalog(catalog, "倒计时")[0].id, "JobsCountdownDemoVC")
        @Assert(searchCatalog(catalog, "ÉCHÉANCE")[0].id, "JobsCountdownDemoVC")
        @Assert(searchCatalog(catalog, "　 ").size, 0)
    }

    @TestCase
    func roundsTheCountdownUpAndNeverShowsNegativeTime(): Unit {
        @Assert(remainingSeconds(7000, 0), 7)
        @Assert(remainingSeconds(7000, 6001), 1)
        @Assert(remainingSeconds(7000, 7000), 0)
        @Assert(remainingSeconds(7000, 9000), 0)
    }

    @TestCase
    func pausesResumesExpiresAndResetsTheCountdown(): Unit {
        let countdown = Countdown()
        @Assert(countdown.remainingSeconds(8000), 7)
        countdown.start(8000)
        countdown.start(9000)
        @Assert(countdown.isRunning(9500), true)
        countdown.pause(10500)
        @Assert(countdown.remainingSeconds(22000), 5)
        @Assert(countdown.isRunning(22000), false)
        countdown.start(22000)
        @Assert(countdown.remainingSeconds(26499), 1)
        @Assert(countdown.remainingSeconds(26500), 0)
        @Assert(countdown.isRunning(26500), false)
        countdown.start(30000)
        @Assert(countdown.remainingSeconds(30000), 7)
        countdown.reset()
        @Assert(countdown.isRunning(30000), false)
        @Assert(countdown.remainingSeconds(30000), 7)
    }

    @TestCase
    func countsUnicodeCharactersAndNormalizesLineEndings(): Unit {
        let summary = summarizeText("总结🙂\r\nHello  世界")
        @Assert(summary.characterCount, 13)
        @Assert(summary.wordCount, 3)
        @Assert(summary.lineCount, 2)
        let empty = summarizeText("")
        @Assert(empty.characterCount, 0)
        @Assert(empty.wordCount, 0)
        @Assert(empty.lineCount, 0)
    }
}
