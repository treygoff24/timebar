import CoreGraphics

public enum AppConstants {
    /// Width of the per-zone info column (icon, name, abbreviation, live time).
    public static let rowInfoColumnWidth: CGFloat = 178
    /// Width of a single hour column in the 24-hour strip.
    public static let hourCellWidth: CGFloat = 24
    /// Hours shown in the strip — one full day, fits without horizontal scroll.
    public static let hourColumnCount = 24
    /// Height of one timezone row; the info column and strip share it.
    public static let timelineRowHeight: CGFloat = 44
    /// Vertical gap between rows.
    public static let rowGap: CGFloat = 6
    /// Gap between the info column and the strip within a row.
    public static let infoStripSpacing: CGFloat = 8
    /// Leading/trailing padding around the grid content.
    public static let gridHorizontalPadding: CGFloat = 12
}
