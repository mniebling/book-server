ContentType := [
	OpdsCatalog,
	PlainText,
].{

	## Convert a ContentType tag to its actual HTTP header value.
	to_header : ContentType -> Str
	to_header = |content_type| {
		match content_type {
			OpdsCatalog => "application/atom+xml;profile=opds-catalog;kind=acquisition"
			PlainText => "text/plain"
		}
	}
}
