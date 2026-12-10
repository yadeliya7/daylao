import UIKit

enum PdfExportService {
    static func buildMemoirPDF(
        entries: [DailyEntry],
        userName: String,
        strings s: DaylaoStrings
    ) throws -> URL {
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8) // A4
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        let sorted = entries.sorted { $0.date < $1.date }

        let dateFormatter = DateFormatter()
        dateFormatter.locale = s.locale
        dateFormatter.dateFormat = "d MMMM yyyy, EEEE"

        let data = renderer.pdfData { ctx in
            // Cover Page
            ctx.beginPage()
            let titleAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont(name: "Georgia-Bold", size: 42) ?? .boldSystemFont(ofSize: 42),
                .foregroundColor: UIColor(red: 0.82, green: 0.38, blue: 0.24, alpha: 1.0)
            ]
            let subAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont(name: "Georgia", size: 18) ?? .systemFont(ofSize: 18),
                .foregroundColor: UIColor.darkGray
            ]
            let italicAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont(name: "Georgia-Italic", size: 14) ?? .italicSystemFont(ofSize: 14),
                .foregroundColor: UIColor.gray
            ]

            let titleStr = "DAYLAO" as NSString
            let titleSize = titleStr.size(withAttributes: titleAttr)
            titleStr.draw(at: CGPoint(x: (pageRect.width - titleSize.width) / 2, y: 310), withAttributes: titleAttr)

            let author = (userName.isEmpty ? s.guestName : userName) as NSString
            let authorSize = author.size(withAttributes: subAttr)
            author.draw(at: CGPoint(x: (pageRect.width - authorSize.width) / 2, y: 372), withAttributes: subAttr)

            let tagline = s.tagline as NSString
            let tagSize = tagline.size(withAttributes: italicAttr)
            tagline.draw(at: CGPoint(x: (pageRect.width - tagSize.width) / 2, y: 416), withAttributes: italicAttr)

            // Entry Pages
            let margin: CGFloat = 46
            let contentWidth = pageRect.width - margin * 2

            for entry in sorted {
                ctx.beginPage()
                var y: CGFloat = margin

                let headerAttr: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 16, weight: .bold),
                    .foregroundColor: UIColor.label
                ]
                let moodAttr: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 13, weight: .semibold),
                    .foregroundColor: UIColor.secondaryLabel
                ]
                let storyAttr: [NSAttributedString.Key: Any] = [
                    .font: UIFont(name: "Georgia-Italic", size: 13.5) ?? .italicSystemFont(ofSize: 13.5),
                    .foregroundColor: UIColor.darkGray
                ]
                let bodyAttr: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 12.5),
                    .foregroundColor: UIColor.black
                ]

                let dateTitle = dateFormatter.string(from: entry.date) as NSString
                dateTitle.draw(at: CGPoint(x: margin, y: y), withAttributes: headerAttr)

                let moodLabel = "\(entry.mood.emoji) \(s.moodName(entry.mood))" as NSString
                let moodSize = moodLabel.size(withAttributes: moodAttr)
                moodLabel.draw(at: CGPoint(x: pageRect.width - margin - moodSize.width, y: y + 2), withAttributes: moodAttr)
                y += 30

                // Divider
                UIColor.systemGray4.setStroke()
                let line = UIBezierPath()
                line.move(to: CGPoint(x: margin, y: y))
                line.addLine(to: CGPoint(x: pageRect.width - margin, y: y))
                line.lineWidth = 0.75
                line.stroke()
                y += 18

                if let story = entry.effectiveStory, !story.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    let rect = CGRect(x: margin, y: y, width: contentWidth, height: 220)
                    let bounding = (story as NSString).boundingRect(with: CGSize(width: contentWidth, height: 220), options: .usesLineFragmentOrigin, attributes: storyAttr, context: nil)
                    (story as NSString).draw(in: rect, withAttributes: storyAttr)
                    y += bounding.height + 20
                }

                if let note = entry.note, !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    let rect = CGRect(x: margin, y: y, width: contentWidth, height: 240)
                    let bounding = (note as NSString).boundingRect(with: CGSize(width: contentWidth, height: 240), options: .usesLineFragmentOrigin, attributes: bodyAttr, context: nil)
                    (note as NSString).draw(in: rect, withAttributes: bodyAttr)
                    y += bounding.height + 24
                }

                // Up to 3 Photos
                var x = margin
                for filename in entry.mediaFilenames.prefix(3) {
                    if let img = AppState.loadImage(filename: filename) {
                        let imgRect = CGRect(x: x, y: y, width: 155, height: 120)
                        ctx.cgContext.saveGState()
                        UIBezierPath(roundedRect: imgRect, cornerRadius: 10).addClip()
                        img.draw(in: imgRect)
                        ctx.cgContext.restoreGState()
                        x += 168
                    }
                }

                // Footer
                let footer = s.createdWithDaylao as NSString
                let fSize = footer.size(withAttributes: italicAttr)
                footer.draw(at: CGPoint(x: pageRect.width - margin - fSize.width, y: pageRect.height - 38), withAttributes: italicAttr)
            }
        }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Daylao_Memoir.pdf")
        try data.write(to: url, options: .atomic)
        return url
    }
}
