# Hidden checks for soft-delete-restore.
POST {{host}}/api/users
{"user": {"username": "sd_a_{{uid}}", "email": "sd_a_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "sd_b_{{uid}}", "email": "sd_b_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
other: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Restore {{uid}} me", "description": "desc", "body": "body", "tagList": ["sdtag{{uid}}"]}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"
created: jsonpath "$.article.createdAt"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Restore {{uid}} stays", "description": "desc", "body": "body"}}
HTTP 201
[Captures]
live: jsonpath "$.article.slug"

POST {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{other}}
{"comment": {"body": "kept comment"}}
HTTP 201

POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{other}}
HTTP 200

POST {{host}}/api/profiles/sd_a_{{uid}}/follow
Authorization: Token {{other}}
HTTP 200

# Restore needs a token, and a live article is not restorable.
POST {{host}}/api/articles/{{slug}}/restore
HTTP 401

POST {{host}}/api/articles/{{slug}}/restore
Authorization: Token {{token}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

POST {{host}}/api/articles/no-such-slug-{{uid}}/restore
Authorization: Token {{token}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

# Delete as before.
DELETE {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
HTTP 204

GET {{host}}/api/articles/{{slug}}
HTTP 404

GET {{host}}/api/articles?tag=sdtag{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 0

GET {{host}}/api/articles?author=sd_a_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 1

# Not the author.
POST {{host}}/api/articles/{{slug}}/restore
Authorization: Token {{other}}
HTTP 403
[Asserts]
jsonpath "$.errors.article[0]" == "forbidden"

GET {{host}}/api/articles/{{slug}}
HTTP 404

# The author restores it.
POST {{host}}/api/articles/{{slug}}/restore
Authorization: Token {{token}}
HTTP 200
[Asserts]
jsonpath "$.article.slug" == "{{slug}}"
jsonpath "$.article.title" == "Restore {{uid}} me"
jsonpath "$.article.body" == "body"
jsonpath "$.article.createdAt" == "{{created}}"
jsonpath "$.article.tagList" count == 1
jsonpath "$.article.tagList[0]" == "sdtag{{uid}}"
jsonpath "$.article.favoritesCount" == 1
jsonpath "$.article.favorited" == false
jsonpath "$.article.author.username" == "sd_a_{{uid}}"

# Back in every read.
GET {{host}}/api/articles/{{slug}}
Authorization: Token {{other}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == true
jsonpath "$.article.favoritesCount" == 1

GET {{host}}/api/articles/{{slug}}/comments
HTTP 200
[Asserts]
jsonpath "$.comments" count == 1
jsonpath "$.comments[0].body" == "kept comment"

GET {{host}}/api/articles?tag=sdtag{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 1
jsonpath "$.articles[0].slug" == "{{slug}}"

GET {{host}}/api/articles?author=sd_a_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 2

GET {{host}}/api/articles?favorited=sd_b_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 1
jsonpath "$.articles[0].slug" == "{{slug}}"

GET {{host}}/api/articles/feed
Authorization: Token {{other}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 2

# Restoring twice: the second time it is not deleted.
POST {{host}}/api/articles/{{slug}}/restore
Authorization: Token {{token}}
HTTP 404
