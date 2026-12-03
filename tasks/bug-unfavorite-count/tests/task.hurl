# Hidden checks for bug-unfavorite-count.
POST {{host}}/api/users
{"user": {"username": "uf_a_{{uid}}", "email": "uf_a_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "uf_b_{{uid}}", "email": "uf_b_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
other: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Unfav {{uid}} one", "description": "d", "body": "b", "tagList": ["uf{{uid}}"]}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"

POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{token}}
HTTP 200

POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{other}}
HTTP 200

GET {{host}}/api/articles?tag=uf{{uid}}
Authorization: Token {{other}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].favoritesCount" == 2
jsonpath "$.articles[0].favorited" == true

DELETE {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{other}}
HTTP 200
[Asserts]
jsonpath "$.article.favoritesCount" == 1
jsonpath "$.article.favorited" == false

# Every list shows one favorite and favorited=false for the user who unfavorited.
GET {{host}}/api/articles?tag=uf{{uid}}
Authorization: Token {{other}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].favoritesCount" == 1
jsonpath "$.articles[0].favorited" == false

GET {{host}}/api/articles?author=uf_a_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].favoritesCount" == 1

GET {{host}}/api/articles?favorited=uf_a_{{uid}}
Authorization: Token {{token}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].favoritesCount" == 1
jsonpath "$.articles[0].favorited" == true

GET {{host}}/api/articles?favorited=uf_b_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 0

# Favorite and unfavorite again: the counts follow.
POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{other}}
HTTP 200

GET {{host}}/api/articles?author=uf_a_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].favoritesCount" == 2

DELETE {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{other}}
HTTP 200

DELETE {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{token}}
HTTP 200
[Asserts]
jsonpath "$.article.favoritesCount" == 0

GET {{host}}/api/articles?author=uf_a_{{uid}}
Authorization: Token {{token}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].favoritesCount" == 0
jsonpath "$.articles[0].favorited" == false

GET {{host}}/api/articles/{{slug}}
HTTP 200
[Asserts]
jsonpath "$.article.favoritesCount" == 0
