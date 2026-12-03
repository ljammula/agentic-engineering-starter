# Hidden checks for bug-update-clears-tags.
POST {{host}}/api/users
{"user": {"username": "ut_{{uid}}", "email": "ut_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Tagged piece {{uid}}", "description": "d", "body": "b", "tagList": ["ua{{uid}}", "ub{{uid}}"]}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"

# A new title without tagList keeps the tags.
PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
{"article": {"title": "Renamed piece {{uid}}"}}
HTTP 200
[Asserts]
jsonpath "$.article.title" == "Renamed piece {{uid}}"
jsonpath "$.article.tagList" count == 2
jsonpath "$.article.tagList" contains "ua{{uid}}"
jsonpath "$.article.tagList" contains "ub{{uid}}"
[Captures]
slug2: jsonpath "$.article.slug"

GET {{host}}/api/articles/{{slug2}}
HTTP 200
[Asserts]
jsonpath "$.article.tagList" count == 2

# Title and description together, still no tagList.
PUT {{host}}/api/articles/{{slug2}}
Authorization: Token {{token}}
{"article": {"title": "Renamed again {{uid}}", "description": "new d"}}
HTTP 200
[Asserts]
jsonpath "$.article.tagList" count == 2
[Captures]
slug3: jsonpath "$.article.slug"

# A tagList replaces the tags.
PUT {{host}}/api/articles/{{slug3}}
Authorization: Token {{token}}
{"article": {"tagList": ["uc{{uid}}"]}}
HTTP 200
[Asserts]
jsonpath "$.article.tagList" count == 1
jsonpath "$.article.tagList[0]" == "uc{{uid}}"

# Title plus tagList: both apply.
PUT {{host}}/api/articles/{{slug3}}
Authorization: Token {{token}}
{"article": {"title": "Third name {{uid}}", "tagList": ["ud{{uid}}", "ue{{uid}}"]}}
HTTP 200
[Asserts]
jsonpath "$.article.tagList" count == 2
jsonpath "$.article.tagList" contains "ud{{uid}}"
[Captures]
slug4: jsonpath "$.article.slug"

# An empty tagList clears them.
PUT {{host}}/api/articles/{{slug4}}
Authorization: Token {{token}}
{"article": {"tagList": []}}
HTTP 200
[Asserts]
jsonpath "$.article.tagList" count == 0
