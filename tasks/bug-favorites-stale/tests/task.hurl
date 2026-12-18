# Hidden checks for bug-favorites-stale.
POST {{host}}/api/users
{"user": {"username": "fa_{{uid}}", "email": "fa_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tokenA: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "fb_{{uid}}", "email": "fb_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tokenB: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{tokenA}}
{"article": {"title": "Favorites {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"

POST {{host}}/api/profiles/fa_{{uid}}/follow
Authorization: Token {{tokenB}}
HTTP 200

POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == true
jsonpath "$.article.favoritesCount" == 1

DELETE {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == false
jsonpath "$.article.favoritesCount" == 0

GET {{host}}/api/articles/{{slug}}
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == false
jsonpath "$.article.favoritesCount" == 0

GET {{host}}/api/articles?author=fa_{{uid}}
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].favorited" == false
jsonpath "$.articles[0].favoritesCount" == 0

GET {{host}}/api/articles/feed
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].favorited" == false
jsonpath "$.articles[0].favoritesCount" == 0

GET {{host}}/api/articles?favorited=fb_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 0
jsonpath "$.articles" count == 0

# Favoriting again counts once, everywhere.
POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.article.favoritesCount" == 1

GET {{host}}/api/articles?favorited=fb_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 1
jsonpath "$.articles" count == 1
jsonpath "$.articles[0].favoritesCount" == 1

GET {{host}}/api/articles/{{slug}}
Authorization: Token {{tokenB}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == true
jsonpath "$.article.favoritesCount" == 1
