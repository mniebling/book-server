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
			\\  <link rel="self" href="/opds" type="application/atom+xml;profile=opds-catalog;kind=acquisition"/>

		feed = books.map(
			|book| {
				\\  <entry>
				\\    <id>urn:book-server:book:${escape_xml(book.id)}</id>
				\\    <title>${escape_xml(book.title)}</title>
				\\    <link rel="http://opds-spec.org/acquisition" href="/books/${escape_xml(book.id)}" type="application/epub+zip"/>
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

## Escapes special XML characters so the string is safe inside an XML element or attribute.
escape_xml : Str -> Str
escape_xml = |input|
	# `"` only needs to be escaped inside attributes, but it's harmless to escape that in elements too.
	input
		.replace_each("&", "&amp;")
		.replace_each("<", "&lt;")
		.replace_each(">", "&gt;")
		.replace_each("\"", "&quot;")

# MARK: Tests
# -----------------------------------------------

# Empty list
expect Opds.render_feed([]) ==
	\\<?xml version="1.0" encoding="UTF-8"?>
	\\<feed xmlns="http://www.w3.org/2005/Atom">
	\\  <id>urn:book-server:root</id>
	\\  <title>Book Server</title>
	\\  <updated>2026-12-25T00:00:00Z</updated>
	\\  <link rel="self" href="/opds" type="application/atom+xml;profile=opds-catalog;kind=acquisition"/>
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
	\\  <link rel="self" href="/opds" type="application/atom+xml;profile=opds-catalog;kind=acquisition"/>
	\\  <entry>
	\\    <id>urn:book-server:book:1</id>
	\\    <title>Sherlock Holmes</title>
	\\    <link rel="http://opds-spec.org/acquisition" href="/books/1" type="application/epub+zip"/>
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
	\\  <link rel="self" href="/opds" type="application/atom+xml;profile=opds-catalog;kind=acquisition"/>
	\\  <entry>
	\\    <id>urn:book-server:book:1</id>
	\\    <title>Sherlock Holmes</title>
	\\    <link rel="http://opds-spec.org/acquisition" href="/books/1" type="application/epub+zip"/>
	\\    <updated>2026-12-25T00:00:00Z</updated>
	\\  </entry>
	\\  <entry>
	\\    <id>urn:book-server:book:2</id>
	\\    <title>Dracula</title>
	\\    <link rel="http://opds-spec.org/acquisition" href="/books/2" type="application/epub+zip"/>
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
	\\  <link rel="self" href="/opds" type="application/atom+xml;profile=opds-catalog;kind=acquisition"/>
	\\  <entry>
	\\    <id>urn:book-server:book:1</id>
	\\    <title>Tom &amp; Jerry &lt;1&gt;</title>
	\\    <link rel="http://opds-spec.org/acquisition" href="/books/1" type="application/epub+zip"/>
	\\    <updated>2026-12-25T00:00:00Z</updated>
	\\  </entry>
	\\</feed>
