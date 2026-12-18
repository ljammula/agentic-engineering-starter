# Hidden checks for bug-article-owner-checks.
POST {{host}}/api/users
{"user": {"username": "oa_{{uid}}", "email": "oa_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
owner: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "ob_{{uid}}", "email": "ob_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
other: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{owner}}
{"article": {"title": "Owned piece {{uid}}", "description": "d", "body": "b", "tagList": ["oa{{uid}}"]}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"

# Another user cannot edit it.
PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{other}}
{"article": {"title": "Taken over {{uid}}", "body": "changed"}}
HTTP 403
[Asserts]
jsonpath "$.errors.article[0]" == "forbidden"

GET {{host}}/api/articles/{{slug}}
HTTP 200
[Asserts]
jsonpath "$.article.title" == "Owned piece {{uid}}"
jsonpath "$.article.body" == "b"

# Another user cannot remove it.
DELETE {{host}}/api/articles/{{slug}}
Authorization: Token {{other}}
HTTP 403
[Asserts]
jsonpath "$.errors.article[0]" == "forbidden"

GET {{host}}/api/articles/{{slug}}
HTTP 200
[Asserts]
jsonpath "$.article.title" == "Owned piece {{uid}}"

# Others can still favorite and comment.
POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{other}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == true

POST {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{other}}
{"comment": {"body": "nice"}}
HTTP 201

# The author can edit and delete.
PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{owner}}
{"article": {"body": "edited by owner"}}
HTTP 200
[Asserts]
jsonpath "$.article.body" == "edited by owner"

DELETE {{host}}/api/articles/{{slug}}
Authorization: Token {{owner}}
HTTP 204

GET {{host}}/api/articles/{{slug}}
HTTP 404
