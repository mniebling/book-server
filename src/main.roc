app [Context, program] {
	http: "https://github.com/roc-lang/http/releases/download/1.0.0/6ZUwqYhCS8PU9Mo6MF7oV82ET2o7KYb57CLKDq4cq4sS.tar.zst",
	pf: platform "https://github.com/roc-lang/basic-webserver/releases/download/0.22.0/BM2BUXA8mwbcoKPUfRV8cLtsUdnsSBPwjNLPRUJQAQ7Q.tar.zst",
	roc: "0.1.0",
}

import http.Response
import pf.Server
import pf.Stdout

# `init!` produces this immutable context once. Every request receives it.
Context : {}

program = { init!, respond!, shutdown! }

# `init!` can validate configuration, run migrations, or prepare immutable startup data.
# Here we have no startup data, so its context is `{}`.
init! : () => Try({ config : Server.Config, context : Context }, [Exit(I64)])
init! = || {
	config = Server.default_config
		.with_access_log(
			Server.json_lines_access_log({
				target: Server.path_without_query,
				max_buffered_events: 128,
			}),
		)
	Ok({ config, context: {} })
}

respond! : Server.Request, Context => Try(Server.Outcome, [ServerErr(Str)])
respond! = |request, _context| {
	match request.target() {
		Resource({ raw_path: path, .. }) => {
			result = route(path)
			Ok(text_response(result.status, result.body))
		}

		# Authority (CONNECT) and Asterisk (OPTIONS *) targets.
		_ => Ok(text_response(400, "Not supported"))
	}
}

shutdown! : Server.ShutdownReason, Context => Try({}, [Exit(I64)])
shutdown! = |_reason, _context| Ok({})

# Extreme MVP: a server who returns 200 OK for /health and 404 for everything else.
route : Str -> { status : U16, body : Str }
route = |path| {
	match path {
		"/health" => { status: 200, body: "ok" }
		_ => { status: 404, body: "Not found" }
	}
}

text_response : U16, Str -> Server.Outcome
text_response = |status, body|
	Server.respond(
		Response.from_status(status)
			.with_headers([{ name: "Content-Type", value: "text/plain; charset=utf-8" }])
			.with_body(Str.to_utf8(body)),
	)

expect route("/health").status == 200
expect route("/health").body == "ok"

expect route("/wrong").status == 404
expect route("/wrong").body == "Not found"
