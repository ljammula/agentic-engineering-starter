# Hidden checks for bug-unfollow-stale.
POST {{host}}/api/users
{"user": {"username": "ua_{{uid}}", "email": "ua_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tokenA: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "ub_{{uid}}", "email": "ub_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tokenB: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{tokenA}}
{"article": {"title": "Follow me {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"

POST {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{tokenA}}
{"comment": {"body": "first"}}
HTTP 201

POST {{host}}/api/profiles/ua_{{uid}}/follow
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.profile.following" == true

GET {{host}}/api/articles/feed
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 1

DELETE {{host}}/api/profiles/ua_{{uid}}/follow
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.profile.following" == false

GET {{host}}/api/profiles/ua_{{uid}}
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.profile.following" == false

GET {{host}}/api/articles/{{slug}}
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.article.author.following" == false

GET {{host}}/api/articles?author=ua_{{uid}}
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].author.following" == false

GET {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.comments[0].author.following" == false

GET {{host}}/api/articles/feed
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 0
jsonpath "$.articles" count == 0

# Following again brings everything back.
POST {{host}}/api/profiles/ua_{{uid}}/follow
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.profile.following" == true

GET {{host}}/api/articles/feed
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 1
jsonpath "$.articles[0].author.following" == true
