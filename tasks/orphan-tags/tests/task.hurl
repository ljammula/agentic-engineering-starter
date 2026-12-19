# Hidden checks for orphan-tags.
POST {{host}}/api/users
{"user": {"username": "ot_{{uid}}", "email": "ot_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Tagged one {{uid}}", "description": "d", "body": "b", "tagList": ["ox{{uid}}", "oy{{uid}}", "shared{{uid}}"]}}
HTTP 201
[Captures]
a1: jsonpath "$.article.slug"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Tagged two {{uid}}", "description": "d", "body": "b", "tagList": ["oz{{uid}}", "shared{{uid}}"]}}
HTTP 201
[Captures]
a2: jsonpath "$.article.slug"

GET {{host}}/api/tags
HTTP 200
[Asserts]
jsonpath "$.tags" contains "ox{{uid}}"
jsonpath "$.tags" contains "oy{{uid}}"
jsonpath "$.tags" contains "oz{{uid}}"
jsonpath "$.tags" contains "shared{{uid}}"

# Taking a tag off an article by an edit.
PUT {{host}}/api/articles/{{a1}}
Authorization: Token {{token}}
{"article": {"tagList": ["oy{{uid}}", "shared{{uid}}"]}}
HTTP 200

GET {{host}}/api/tags
HTTP 200
[Asserts]
jsonpath "$.tags" not contains "ox{{uid}}"
jsonpath "$.tags" contains "oy{{uid}}"
jsonpath "$.tags" contains "oz{{uid}}"
jsonpath "$.tags" contains "shared{{uid}}"

# Deleting an article takes its only-here tags with it, not the shared one.
DELETE {{host}}/api/articles/{{a2}}
Authorization: Token {{token}}
HTTP 204

GET {{host}}/api/tags
HTTP 200
[Asserts]
jsonpath "$.tags" not contains "oz{{uid}}"
jsonpath "$.tags" contains "oy{{uid}}"
jsonpath "$.tags" contains "shared{{uid}}"

# Clearing every tag of an article.
PUT {{host}}/api/articles/{{a1}}
Authorization: Token {{token}}
{"article": {"tagList": []}}
HTTP 200

GET {{host}}/api/tags
HTTP 200
[Asserts]
jsonpath "$.tags" not contains "oy{{uid}}"
jsonpath "$.tags" not contains "shared{{uid}}"

# A removed tag comes back when an article gets it again.
PUT {{host}}/api/articles/{{a1}}
Authorization: Token {{token}}
{"article": {"tagList": ["ox{{uid}}"]}}
HTTP 200

GET {{host}}/api/tags
HTTP 200
[Asserts]
jsonpath "$.tags" contains "ox{{uid}}"
jsonpath "$.tags" not contains "oy{{uid}}"
