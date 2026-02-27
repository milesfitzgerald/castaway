import XCTest
@testable import Castaway

final class RSSParserTests: XCTestCase {

    let sampleFeed = """
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0" xmlns:itunes="http://www.itunes.com/dtds/podcast-1.0.dtd">
      <channel>
        <title>Test Podcast</title>
        <description>A test podcast feed</description>
        <itunes:author>Test Author</itunes:author>
        <itunes:image href="https://example.com/artwork.jpg"/>
        <item>
          <title>Episode 1</title>
          <description>First episode description</description>
          <guid>ep-001</guid>
          <pubDate>Mon, 01 Jan 2024 10:00:00 +0000</pubDate>
          <itunes:duration>1:23:45</itunes:duration>
          <enclosure url="https://example.com/ep1.mp3" type="audio/mpeg" length="12345"/>
        </item>
        <item>
          <title>Episode 2</title>
          <description>Second episode description</description>
          <guid>ep-002</guid>
          <pubDate>Mon, 08 Jan 2024 10:00:00 +0000</pubDate>
          <itunes:duration>45:30</itunes:duration>
          <enclosure url="https://example.com/ep2.mp3" type="audio/mpeg" length="9876"/>
        </item>
      </channel>
    </rss>
    """.data(using: .utf8)!

    func testParsesChannelMetadata() {
        let parser = RSSParser(feedURL: "https://example.com/feed.rss")
        XCTAssertTrue(parser.parse(data: sampleFeed))
        XCTAssertEqual(parser.podcastMeta.title, "Test Podcast")
        XCTAssertEqual(parser.podcastMeta.description, "A test podcast feed")
        XCTAssertEqual(parser.podcastMeta.author, "Test Author")
        XCTAssertEqual(parser.podcastMeta.artworkURL, "https://example.com/artwork.jpg")
    }

    func testParsesEpisodes() {
        let parser = RSSParser(feedURL: "https://example.com/feed.rss")
        XCTAssertTrue(parser.parse(data: sampleFeed))
        XCTAssertEqual(parser.episodes.count, 2)
    }

    func testParsesEpisodeFields() {
        let parser = RSSParser(feedURL: "https://example.com/feed.rss")
        _ = parser.parse(data: sampleFeed)
        let ep = parser.episodes[0]
        XCTAssertEqual(ep.guid, "ep-001")
        XCTAssertEqual(ep.title, "Episode 1")
        XCTAssertEqual(ep.audioURL, "https://example.com/ep1.mp3")
        XCTAssertNotNil(ep.publishDate)
    }

    func testParsesDurationHHMMSS() {
        let parser = RSSParser(feedURL: "https://example.com/feed.rss")
        _ = parser.parse(data: sampleFeed)
        // 1:23:45 = 3600 + 1380 + 45 = 5025
        XCTAssertEqual(parser.episodes[0].duration, 5025, accuracy: 1)
    }

    func testParsesDurationMMSS() {
        let parser = RSSParser(feedURL: "https://example.com/feed.rss")
        _ = parser.parse(data: sampleFeed)
        // 45:30 = 2700 + 30 = 2730
        XCTAssertEqual(parser.episodes[1].duration, 2730, accuracy: 1)
    }
}
