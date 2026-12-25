Router :: [].{
	# Extreme MVP: the routing returns 200 OK for /health and 404 for everything else.
	route : Str -> { status : U16, body : Str }
	route = |path| {
		match path {
			"/health" => { status: 200, body: "ok" }
			_ => { status: 404, body: "Not found" }
		}
	}

	expect route("/health").status == 200
	expect route("/health").body == "ok"

	expect route("/wrong").status == 404
	expect route("/wrong").body == "Not found"
}
