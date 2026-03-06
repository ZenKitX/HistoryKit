# Changelog

All notable changes to HistoryKit will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-03-06

### Added
- Initial release of HistoryKit
- HistoryItem model with id, title, subtitle, timestamp, and metadata
- HistoryService for managing history items
- Local persistence with SharedPreferences
- Search functionality by title and subtitle
- Date range filtering
- Today and this week quick filters
- Statistics tracking (total, today, this week)
- JSON import/export functionality
- Configurable maximum items limit
- Relative time formatting ("2 hours ago")
- UI Components: HistoryList and HistoryItemWidget
- Swipe to delete support
- Pull to refresh support
- Custom builders for items, empty state, and separators
- Comprehensive test coverage (26 tests)
- Complete documentation and examples

### Features
- Generic and flexible history item model
- Type-safe with null safety support
- Automatic persistence to local storage
- Memory-efficient with item limits
- Platform-independent (works on all Flutter platforms)
- Ready-to-use UI components with customization options
