-- Legacy entry points for installed modules. Windows load on demand.
local function show(module)
    return function(opts) return require(module).show(opts) end
end
return {
    showFinishedBooksDialog = show("screens/stats/sui_finished_books_window"),
    showReadingInsightsWindow = show("screens/insights/sui_insights_window"),
    showStreakManagerWindow = show("screens/insights/sui_streak_window"),
    showBookStatsFromFile = show("screens/stats/sui_book_stats_window"),
}
