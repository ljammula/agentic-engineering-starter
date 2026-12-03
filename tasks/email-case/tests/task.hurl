# Hidden checks for email-case.
POST {{host}}/api/users
{"user": {"username": "ec1_{{uid}}", "email": "Ann_{{uid}}@Example.com", "password": "password123"}}
HTTP 201
[Asserts]
jsonpath "$.user.email" == "Ann_{{uid}}@Example.com"
[Captures]
t1: jsonpath "$.user.token"

# Same email, other casing.
POST {{host}}/api/users
{"user": {"username": "ec2_{{uid}}", "email": "ann_{{uid}}@example.com", "password": "password123"}}
HTTP 409
[Asserts]
jsonpath "$.errors.email[0]" == "has already been taken"
jsonpath "$[?count($.*) == 1]" exists

POST {{host}}/api/users
{"user": {"username": "ec3_{{uid}}", "email": "ec3_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
t3: jsonpath "$.user.token"

# Login with any casing.
POST {{host}}/api/users/login
{"user": {"email": "ANN_{{uid}}@EXAMPLE.COM", "password": "password123"}}
HTTP 200
[Asserts]
jsonpath "$.user.username" == "ec1_{{uid}}"
jsonpath "$.user.email" == "Ann_{{uid}}@Example.com"

POST {{host}}/api/users/login
{"user": {"email": "ann_{{uid}}@example.com", "password": "password123"}}
HTTP 200

POST {{host}}/api/users/login
{"user": {"email": "ANN_{{uid}}@EXAMPLE.COM", "password": "wrongpass123"}}
HTTP 401

# Update to another user's email in another case.
PUT {{host}}/api/user
Authorization: Token {{t3}}
{"user": {"email": "ANN_{{uid}}@example.com"}}
HTTP 409
[Asserts]
jsonpath "$.errors.email[0]" == "has already been taken"

GET {{host}}/api/user
Authorization: Token {{t3}}
HTTP 200
[Asserts]
jsonpath "$.user.email" == "ec3_{{uid}}@test.com"

# Own email, case change only.
PUT {{host}}/api/user
Authorization: Token {{t1}}
{"user": {"email": "ANN_{{uid}}@example.com"}}
HTTP 200
[Asserts]
jsonpath "$.user.email" == "ANN_{{uid}}@example.com"
