app [Context, program] {
	http: "https://github.com/roc-lang/http/releases/download/1.0.0/6ZUwqYhCS8PU9Mo6MF7oV82ET2o7KYb57CLKDq4cq4sS.tar.zst",
	pf: platform "https://github.com/roc-lang/basic-webserver/releases/download/0.22.0/BM2BUXA8mwbcoKPUfRV8cLtsUdnsSBPwjNLPRUJQAQ7Q.tar.zst",
	roc: "0.1.0",
}

import http.Response
import pf.Server
import pf.Stdout

import Opds
import Routing/ContentType
import Routing/Router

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
			result = Router.parse(path)

			match result {
				Health => Ok(response(200, "ok", ContentType.PlainText))

				OpdsRoot => {
					books = load_books!() # currently, a hard-coded list
					Ok(
						response(
							200,
							Opds.render_feed(books),
							ContentType.OpdsCatalog,
						),
					)
				}

				NotFound => Ok(response(404, "Not found", ContentType.PlainText))
			}
		}

		# Authority (CONNECT) and Asterisk (OPTIONS *) targets.
		_ => Ok(response(400, "Not supported", ContentType.PlainText))
	}
}

shutdown! : Server.ShutdownReason, Context => Try({}, [Exit(I64)])
shutdown! = |_reason, _context| Ok({})

response : U16, Str, ContentType -> Server.Outcome
response = |status, body, content_type|
	Server.respond(
		Response.from_status(status)
			.with_headers([
				{
					name: "Content-Type",
					value: "${ContentType.to_header(content_type)}; charset=utf-8",
				},
			])
			.with_body(Str.to_utf8(body)),
	)

# TODO: Move this into a module.
load_books! : () => List(Opds.Book)
load_books! = || [
	{ id: "1", title: "Sherlock Holmes" },
	{ id: "2", title: "Dracula" },
]
