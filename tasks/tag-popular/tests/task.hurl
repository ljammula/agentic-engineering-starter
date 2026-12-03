# Hidden checks for tag-popular. The server is fresh, so the tags below are all there is.
POST {{host}}/api/users
{"user": {"username": "tp_{{uid}}", "email": "tp_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Pop one {{uid}}", "description": "d", "body": "b", "tagList": ["tc{{uid}}", "tb{{uid}}", "ta{{uid}}", "td{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Pop two {{uid}}", "description": "d", "body": "b", "tagList": ["tc{{uid}}", "tb{{uid}}", "ta{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Pop three {{uid}}", "description": "d", "body": "b", "tagList": ["tc{{uid}}"]}}
HTTP 201

# Only a deleted article carries tgone; the many-tag article makes more than 10 tags in all.
POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Pop gone {{uid}}", "description": "d", "body": "b", "tagList": ["tgone{{uid}}"]}}
HTTP 201
[Captures]
goneslug: jsonpath "$.article.slug"

DELETE {{host}}/api/articles/{{goneslug}}
Authorization: Token {{token}}
HTTP 204

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Pop many {{uid}}", "description": "d", "body": "b", "tagList": ["x01{{uid}}", "x02{{uid}}", "x03{{uid}}", "x04{{uid}}", "x05{{uid}}", "x06{{uid}}", "x07{{uid}}", "x08{{uid}}", "x09{{uid}}", "x10{{uid}}", "x11{{uid}}", "x12{{uid}}"]}}
HTTP 201

# No auth needed. Sorted by count, then by tag; the default limit is 10.
GET {{host}}/api/tags/popular
HTTP 200
[Asserts]
jsonpath "$.tags" count == 10
jsonpath "$.tags[0].tag" == "tc{{uid}}"
jsonpath "$.tags[0].articlesCount" == 3
jsonpath "$.tags[1].tag" == "ta{{uid}}"
jsonpath "$.tags[1].articlesCount" == 2
jsonpath "$.tags[2].tag" == "tb{{uid}}"
jsonpath "$.tags[2].articlesCount" == 2
jsonpath "$.tags[3].tag" == "td{{uid}}"
jsonpath "$.tags[3].articlesCount" == 1
jsonpath "$.tags[4].tag" == "x01{{uid}}"
jsonpath "$.tags[4].articlesCount" == 1

GET {{host}}/api/tags/popular?limit=2
HTTP 200
[Asserts]
jsonpath "$.tags" count == 2
jsonpath "$.tags[0].tag" == "tc{{uid}}"
jsonpath "$.tags[1].tag" == "ta{{uid}}"

# Tags with no (undeleted) article are left out.
GET {{host}}/api/tags/popular?limit=50
HTTP 200
[Asserts]
jsonpath "$.tags" count == 16
jsonpath "$.tags[*].tag" not includes "tgone{{uid}}"

GET {{host}}/api/tags/popular?limit=1
HTTP 200
[Asserts]
jsonpath "$.tags" count == 1

GET {{host}}/api/tags/popular?limit=0
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be between 1 and 50"

GET {{host}}/api/tags/popular?limit=51
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be between 1 and 50"

GET {{host}}/api/tags/popular?limit=-3
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be between 1 and 50"

GET {{host}}/api/tags/popular?limit=abc
HTTP 422
[Asserts]
jsonpath "$.errors.limit[0]" == "must be between 1 and 50"

# The plain tag list still works.
GET {{host}}/api/tags
HTTP 200
[Asserts]
jsonpath "$.tags" includes "tc{{uid}}"
jsonpath "$.tags" includes "td{{uid}}"
