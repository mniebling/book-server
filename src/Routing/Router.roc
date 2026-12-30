Router :: [].{

	Route : [
		Health,
		NotFound,
		OpdsRoot,
	]

	## Returns the HTTP response details for a given raw path string.
	parse : Str -> Route
	parse = |path| {
		match path {
			"/health" => Health
			"/opds" => OpdsRoot
			_ => NotFound
		}
	}

	expect parse("/health") == Health
	expect parse("/opds") == OpdsRoot
	expect parse("/wrong") == NotFound
}
