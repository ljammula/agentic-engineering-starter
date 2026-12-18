# Hidden checks for bug-gone-article-routes.
POST {{host}}/api/users
{"user": {"username": "ga_{{uid}}", "email": "ga_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tokenA: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{tokenA}}
{"article": {"title": "Short lived {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
gone: jsonpath "$.article.slug"

DELETE {{host}}/api/articles/{{gone}}
Authorization: Token {{tokenA}}
HTTP 204

POST {{host}}/api/articles/{{gone}}/comments
Authorization: Token {{tokenA}}
{"comment": {"body": "anyone there?"}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

GET {{host}}/api/articles/{{gone}}/comments
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

POST {{host}}/api/articles/{{gone}}/favorite
Authorization: Token {{tokenA}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

DELETE {{host}}/api/articles/{{gone}}/favorite
Authorization: Token {{tokenA}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

GET {{host}}/api/articles/{{gone}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

PUT {{host}}/api/articles/{{gone}}
Authorization: Token {{tokenA}}
{"article": {"description": "edited"}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

DELETE {{host}}/api/articles/{{gone}}
Authorization: Token {{tokenA}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

DELETE {{host}}/api/articles/{{gone}}/comments/1
Authorization: Token {{tokenA}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

POST {{host}}/api/articles/never-written-{{uid}}/comments
Authorization: Token {{tokenA}}
{"comment": {"body": "anyone there?"}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

# A live article still works.
POST {{host}}/api/articles
Authorization: Token {{tokenA}}
{"article": {"title": "Still here {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
live: jsonpath "$.article.slug"

POST {{host}}/api/articles/{{live}}/comments
Authorization: Token {{tokenA}}
{"comment": {"body": "hello"}}
HTTP 201

GET {{host}}/api/articles/{{live}}/comments
HTTP 200
[Asserts]
jsonpath "$.comments" count == 1

POST {{host}}/api/articles/{{live}}/favorite
Authorization: Token {{tokenA}}
HTTP 200
[Asserts]
jsonpath "$.article.favoritesCount" == 1
