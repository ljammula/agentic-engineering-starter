# Hidden checks for bug-tag-offset.
POST {{host}}/api/users
{"user": {"username": "to_{{uid}}", "email": "to_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Tagoff {{uid}} n1", "description": "d", "body": "b", "tagList": ["to{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Tagoff {{uid}} n2", "description": "d", "body": "b", "tagList": ["to{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Tagoff {{uid}} n3", "description": "d", "body": "b", "tagList": ["to{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Tagoff {{uid}} n4", "description": "d", "body": "b", "tagList": ["to{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Tagoff {{uid}} n5", "description": "d", "body": "b", "tagList": ["to{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Tagoff {{uid}} other", "description": "d", "body": "b", "tagList": ["else{{uid}}"]}}
HTTP 201

# Newest first; each page is a different window.
GET {{host}}/api/articles?tag=to{{uid}}&limit=2&offset=0
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].slug" == "tagoff-{{uid}}-n5"
jsonpath "$.articles[1].slug" == "tagoff-{{uid}}-n4"

GET {{host}}/api/articles?tag=to{{uid}}&limit=2&offset=2
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].slug" == "tagoff-{{uid}}-n3"
jsonpath "$.articles[1].slug" == "tagoff-{{uid}}-n2"

GET {{host}}/api/articles?tag=to{{uid}}&limit=2&offset=4
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 1
jsonpath "$.articles[0].slug" == "tagoff-{{uid}}-n1"

GET {{host}}/api/articles?tag=to{{uid}}&limit=2&offset=5
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 5
jsonpath "$.articles" count == 0

# Without a limit, the offset still applies.
GET {{host}}/api/articles?tag=to{{uid}}&offset=3
HTTP 200
[Asserts]
jsonpath "$.articles" count == 2
jsonpath "$.articles[0].slug" == "tagoff-{{uid}}-n2"

# Other filters keep paging.
GET {{host}}/api/articles?author=to_{{uid}}&limit=2&offset=2
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 6
jsonpath "$.articles[0].slug" == "tagoff-{{uid}}-n4"
