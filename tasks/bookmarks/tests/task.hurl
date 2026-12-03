# Hidden checks for bookmarks.
POST {{host}}/api/users
{"user": {"username": "ba_{{uid}}", "email": "ba_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
ta: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "bb_{{uid}}", "email": "bb_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tb: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "bo_{{uid}}", "email": "bo_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
to: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{to}}
{"article": {"title": "Mark x {{uid}}", "description": "dx", "body": "b", "tagList": ["bm{{uid}}"]}}
HTTP 201
[Captures]
x: jsonpath "$.article.slug"

POST {{host}}/api/articles
Authorization: Token {{to}}
{"article": {"title": "Mark y {{uid}}", "description": "dy", "body": "b"}}
HTTP 201
[Captures]
y: jsonpath "$.article.slug"

POST {{host}}/api/articles
Authorization: Token {{to}}
{"article": {"title": "Mark z {{uid}}", "description": "dz", "body": "b"}}
HTTP 201
[Captures]
z: jsonpath "$.article.slug"

# Auth is required everywhere.
PUT {{host}}/api/articles/{{x}}/bookmark
HTTP 401

DELETE {{host}}/api/articles/{{x}}/bookmark
HTTP 401

GET {{host}}/api/user/bookmarks
HTTP 401

# Unknown slug.
PUT {{host}}/api/articles/no-such-article-{{uid}}/bookmark
Authorization: Token {{ta}}
HTTP 404

DELETE {{host}}/api/articles/no-such-article-{{uid}}/bookmark
Authorization: Token {{ta}}
HTTP 404

# Empty list.
GET {{host}}/api/user/bookmarks
Authorization: Token {{ta}}
HTTP 200
[Asserts]
jsonpath "$.articles" count == 0
jsonpath "$.articlesCount" == 0

PUT {{host}}/api/articles/{{x}}/bookmark
Authorization: Token {{ta}}
HTTP 204

PUT {{host}}/api/articles/{{y}}/bookmark
Authorization: Token {{ta}}
HTTP 204

PUT {{host}}/api/articles/{{z}}/bookmark
Authorization: Token {{ta}}
HTTP 204

# Most recently bookmarked first, list item shape.
GET {{host}}/api/user/bookmarks
Authorization: Token {{ta}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 3
jsonpath "$.articles" count == 3
jsonpath "$.articles[0].slug" == "{{z}}"
jsonpath "$.articles[1].slug" == "{{y}}"
jsonpath "$.articles[2].slug" == "{{x}}"
jsonpath "$.articles[2].description" == "dx"
jsonpath "$.articles[2].tagList[0]" == "bm{{uid}}"
jsonpath "$.articles[2].author.username" == "bo_{{uid}}"
jsonpath "$.articles[2].favorited" == false
jsonpath "$.articles[2].favoritesCount" == 0
jsonpath "$.articles[0].body" not exists

# Bookmarking twice is fine and does not duplicate.
PUT {{host}}/api/articles/{{x}}/bookmark
Authorization: Token {{ta}}
HTTP 204

GET {{host}}/api/user/bookmarks
Authorization: Token {{ta}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 3
jsonpath "$.articles" count == 3

# Paging: the count is before limit and offset.
GET {{host}}/api/user/bookmarks?limit=1&offset=1
Authorization: Token {{ta}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 3
jsonpath "$.articles" count == 1

# Another user has none, and acting for them does not touch this user's list.
GET {{host}}/api/user/bookmarks
Authorization: Token {{tb}}
HTTP 200
[Asserts]
jsonpath "$.articles" count == 0
jsonpath "$.articlesCount" == 0

PUT {{host}}/api/articles/{{x}}/bookmark
Authorization: Token {{tb}}
HTTP 204

DELETE {{host}}/api/articles/{{x}}/bookmark
Authorization: Token {{tb}}
HTTP 204

GET {{host}}/api/user/bookmarks
Authorization: Token {{ta}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 3

# Delete, twice; then bookmark again: it becomes the newest.
DELETE {{host}}/api/articles/{{y}}/bookmark
Authorization: Token {{ta}}
HTTP 204

DELETE {{host}}/api/articles/{{y}}/bookmark
Authorization: Token {{ta}}
HTTP 204

GET {{host}}/api/user/bookmarks
Authorization: Token {{ta}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 2
jsonpath "$.articles[*].slug" not includes "{{y}}"

PUT {{host}}/api/articles/{{y}}/bookmark
Authorization: Token {{ta}}
HTTP 204

GET {{host}}/api/user/bookmarks
Authorization: Token {{ta}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 3
jsonpath "$.articles[0].slug" == "{{y}}"

# A deleted article drops out of the list and the count.
DELETE {{host}}/api/articles/{{z}}
Authorization: Token {{to}}
HTTP 204

GET {{host}}/api/user/bookmarks
Authorization: Token {{ta}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 2
jsonpath "$.articles" count == 2
jsonpath "$.articles[*].slug" not includes "{{z}}"
jsonpath "$.articles[0].slug" == "{{y}}"
