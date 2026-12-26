Opds :: [].{
	Book : {
		id : Str,
		title : Str,
	}

	## A pure function that turns a list of books into an OPDS 1.2 (Atom) feed string.
	render_feed : List(Book) -> Str
	render_feed = |books| {
		xml_declaration = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
		feed_open_tag = "<feed xmlns=\"http://www.w3.org/2005/Atom\">"
		feed_close_tag = "</feed>"

		# Currently, all this indentation is significant.
		feed_metadata_tags =
			\\  <id>urn:book-server:root</id>
			\\  <title>Book Server</title>
			\\  <updated>2026-12-25T00:00:00Z</updated>
			\\  <link rel="self" href="/opds" type="application/atom+xml;profile=opds-catalog;kind=navigation"/>

		feed = books.map(
			|book| {
				\\  <entry>
				\\    <id>urn:book-server:book:${escape_xml_text(book.id)}</id>
				\\    <title>${escape_xml_text(book.title)}</title>
				\\    <updated>2026-12-25T00:00:00Z</updated>
				\\  </entry>
			},
		)

		pieces = [xml_declaration, feed_open_tag, feed_metadata_tags]
			.concat(feed)
			.concat([feed_close_tag])

		Str.join_with(pieces, "\n")
	}
}

## Escapes special XML characters so the string is safe inside an XML element.
escape_xml_text : Str -> Str
escape_xml_text = |input|
	# Right now we only escape elements.
	# If we later need to escape attribute values, we'll also need to escape `"`.
	input
		.replace_each("&", "&amp;")
		.replace_each("<", "&lt;")
		.replace_each(">", "&gt;")

# MARK: Tests
# -----------------------------------------------

# Empty list
expect Opds.render_feed([]) ==
	\\<?xml version="1.0" encoding="UTF-8"?>
	\\<feed xmlns="http://www.w3.org/2005/Atom">
	\\  <id>urn:book-server:root</id>
	\\  <title>Book Server</title>
	\\  <updated>2026-12-25T00:00:00Z</updated>
	\\  <link rel="self" href="/opds" type="application/atom+xml;profile=opds-catalog;kind=navigation"/>
	\\</feed>

# One book
expect Opds.render_feed([
	{ id: "1", title: "Sherlock Holmes" },
]) ==
	\\<?xml version="1.0" encoding="UTF-8"?>
	\\<feed xmlns="http://www.w3.org/2005/Atom">
	\\  <id>urn:book-server:root</id>
	\\  <title>Book Server</title>
	\\  <updated>2026-12-25T00:00:00Z</updated>
	\\  <link rel="self" href="/opds" type="application/atom+xml;profile=opds-catalog;kind=navigation"/>
	\\  <entry>
	\\    <id>urn:book-server:book:1</id>
	\\    <title>Sherlock Holmes</title>
	\\    <updated>2026-12-25T00:00:00Z</updated>
	\\  </entry>
	\\</feed>

# Two books
expect Opds.render_feed([
	{ id: "1", title: "Sherlock Holmes" },
	{ id: "2", title: "Dracula" },
]) ==
	\\<?xml version="1.0" encoding="UTF-8"?>
	\\<feed xmlns="http://www.w3.org/2005/Atom">
	\\  <id>urn:book-server:root</id>
	\\  <title>Book Server</title>
	\\  <updated>2026-12-25T00:00:00Z</updated>
	\\  <link rel="self" href="/opds" type="application/atom+xml;profile=opds-catalog;kind=navigation"/>
	\\  <entry>
	\\    <id>urn:book-server:book:1</id>
	\\    <title>Sherlock Holmes</title>
	\\    <updated>2026-12-25T00:00:00Z</updated>
	\\  </entry>
	\\  <entry>
	\\    <id>urn:book-server:book:2</id>
	\\    <title>Dracula</title>
	\\    <updated>2026-12-25T00:00:00Z</updated>
	\\  </entry>
	\\</feed>

# A book whose title contains XML special characters.
expect Opds.render_feed([
	{ id: "1", title: "Tom & Jerry <1>" },
]) ==
	\\<?xml version="1.0" encoding="UTF-8"?>
	\\<feed xmlns="http://www.w3.org/2005/Atom">
	\\  <id>urn:book-server:root</id>
	\\  <title>Book Server</title>
	\\  <updated>2026-12-25T00:00:00Z</updated>
	\\  <link rel="self" href="/opds" type="application/atom+xml;profile=opds-catalog;kind=navigation"/>
	\\  <entry>
	\\    <id>urn:book-server:book:1</id>
	\\    <title>Tom &amp; Jerry &lt;1&gt;</title>
	\\    <updated>2026-12-25T00:00:00Z</updated>
	\\  </entry>
	\\</feed>
