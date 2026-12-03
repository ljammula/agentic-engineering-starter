# Hidden checks for list-validation.
POST {{host}}/api/users
{"user": {"username": "lv_{{uid}}", "email": "lv_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Paging check {{uid}}", "description": "d", "body": "b"}}
HTTP 201

# Bad limit, on the list.
GET {{host}}/api/articles?limit=0
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be an integer between 1 and 100"

GET {{host}}/api/articles?limit=101
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be an integer between 1 and 100"

GET {{host}}/api/articles?limit=-1
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be an integer between 1 and 100"

GET {{host}}/api/articles?limit=abc
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be an integer between 1 and 100"

GET {{host}}/api/articles?limit=1.5
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be an integer between 1 and 100"

# Bad offset, on the list.
GET {{host}}/api/articles?offset=-1
HTTP 422
[Asserts]
jsonpath "$.errors.offset[0]" == "must be a non-negative integer"

GET {{host}}/api/articles?offset=xyz
HTTP 422
[Asserts]
jsonpath "$.errors.offset[0]" == "must be a non-negative integer"

GET {{host}}/api/articles?limit=5&offset=2.5
HTTP 422
[Asserts]
jsonpath "$.errors.offset[0]" == "must be a non-negative integer"

# Both wrong: limit only.
GET {{host}}/api/articles?limit=0&offset=-1
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be an integer between 1 and 100"
jsonpath "$.errors.offset" not exists

# The same on the feed.
GET {{host}}/api/articles/feed?limit=0
Authorization: Token {{token}}
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be an integer between 1 and 100"

GET {{host}}/api/articles/feed?limit=abc
Authorization: Token {{token}}
HTTP 422

GET {{host}}/api/articles/feed?offset=-3
Authorization: Token {{token}}
HTTP 422
[Asserts]
jsonpath "$.errors.offset[0]" == "must be a non-negative integer"

GET {{host}}/api/articles/feed?limit=500&offset=-3
Authorization: Token {{token}}
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be an integer between 1 and 100"
jsonpath "$.errors.offset" not exists

# Still needs a token.
GET {{host}}/api/articles/feed
HTTP 401

# Valid and missing values behave as before.
GET {{host}}/api/articles?limit=1&offset=0
HTTP 200
[Asserts]
jsonpath "$.articles" count == 1

GET {{host}}/api/articles?limit=100
HTTP 200

GET {{host}}/api/articles?offset=5
HTTP 200
[Asserts]
jsonpath "$.articles" count == 0

GET {{host}}/api/articles
HTTP 200
[Asserts]
jsonpath "$.articles" count == 1

GET {{host}}/api/articles?limit=&offset=
HTTP 200
[Asserts]
jsonpath "$.articles" count == 1

GET {{host}}/api/articles/feed?limit=100&offset=0
Authorization: Token {{token}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 0

GET {{host}}/api/articles/feed
Authorization: Token {{token}}
HTTP 200
