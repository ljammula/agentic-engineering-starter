# Hidden checks for bug-paging-windows.
POST {{host}}/api/users
{"user": {"username": "pa_{{uid}}", "email": "pa_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tokenA: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "pb_{{uid}}", "email": "pb_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tokenB: jsonpath "$.user.token"

POST {{host}}/api/profiles/pa_{{uid}}/follow
Authorization: Token {{tokenB}}
HTTP 200

POST {{host}}/api/articles
Authorization: Token {{tokenA}}
{"article": {"title": "Page 1 {{uid}}", "description": "d", "body": "b", "tagList": ["pg{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{tokenA}}
{"article": {"title": "Page 2 {{uid}}", "description": "d", "body": "b", "tagList": ["pg{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{tokenA}}
{"article": {"title": "Page 3 {{uid}}", "description": "d", "body": "b", "tagList": ["pg{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{tokenA}}
{"article": {"title": "Page 4 {{uid}}", "description": "d", "body": "b", "tagList": ["pg{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{tokenA}}
{"article": {"title": "Page 5 {{uid}}", "description": "d", "body": "b", "tagList": ["pg{{uid}}"]}}
HTTP 201

GET {{host}}/api/articles?author=pa_{{uid}}&limit=2&offset=0
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].title" == "Page 5 {{uid}}"

GET {{host}}/api/articles?author=pa_{{uid}}&limit=2&offset=2
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].title" == "Page 3 {{uid}}"

GET {{host}}/api/articles?author=pa_{{uid}}&limit=2&offset=4
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 1
jsonpath "$.articles[0].title" == "Page 1 {{uid}}"

GET {{host}}/api/articles?tag=pg{{uid}}&limit=2&offset=0
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].title" == "Page 5 {{uid}}"

GET {{host}}/api/articles?tag=pg{{uid}}&limit=2&offset=2
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].title" == "Page 3 {{uid}}"

GET {{host}}/api/articles?tag=pg{{uid}}&limit=2&offset=4
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 1
jsonpath "$.articles[0].title" == "Page 1 {{uid}}"

GET {{host}}/api/articles/feed?limit=2&offset=0
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].title" == "Page 5 {{uid}}"
jsonpath "$.articles[1].title" == "Page 4 {{uid}}"

GET {{host}}/api/articles/feed?limit=2&offset=2
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].title" == "Page 3 {{uid}}"
jsonpath "$.articles[1].title" == "Page 2 {{uid}}"

GET {{host}}/api/articles/feed?limit=2&offset=4
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 1
jsonpath "$.articles[0].title" == "Page 1 {{uid}}"

# The list of all articles, as the report describes it.
GET {{host}}/api/articles?limit=2&offset=0
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].title" == "Page 5 {{uid}}"
jsonpath "$.articles[1].title" == "Page 4 {{uid}}"

GET {{host}}/api/articles?limit=2&offset=2
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].title" == "Page 3 {{uid}}"
jsonpath "$.articles[1].title" == "Page 2 {{uid}}"

GET {{host}}/api/articles?limit=2&offset=4
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 1
jsonpath "$.articles[0].title" == "Page 1 {{uid}}"
