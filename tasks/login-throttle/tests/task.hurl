# Hidden checks for login-throttle.
POST {{host}}/api/users
{"user": {"username": "lt_a_{{uid}}", "email": "Lt_A_{{uid}}@test.com", "password": "password123"}}
HTTP 201

POST {{host}}/api/users
{"user": {"username": "lt_b_{{uid}}", "email": "lt_b_{{uid}}@test.com", "password": "password123"}}
HTTP 201

POST {{host}}/api/users
{"user": {"username": "lt_c_{{uid}}", "email": "lt_c_{{uid}}@test.com", "password": "password123"}}
HTTP 201

# Four failures, then a success resets the count.
POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "password123"}}
HTTP 200

# Four more failures do not lock it: the count started again.
POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "password123"}}
HTTP 200

# Invalid requests (422) do not count: five of them, then a normal failure is still a 401.
POST {{host}}/api/users/login
{"user": {"email": "lt_c_{{uid}}@test.com", "password": "short"}}
HTTP 422

POST {{host}}/api/users/login
{"user": {"email": "lt_c_{{uid}}@test.com", "password": "short"}}
HTTP 422

POST {{host}}/api/users/login
{"user": {"email": "lt_c_{{uid}}@test.com", "password": "short"}}
HTTP 422

POST {{host}}/api/users/login
{"user": {"email": "lt_c_{{uid}}@test.com", "password": "short"}}
HTTP 422

POST {{host}}/api/users/login
{"user": {"email": "lt_c_{{uid}}@test.com", "password": "short"}}
HTTP 422

POST {{host}}/api/users/login
{"user": {"email": "lt_c_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

# Five failures for user A, written in mixed case.
POST {{host}}/api/users/login
{"user": {"email": "LT_a_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_A_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_a_{{uid}}@TEST.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_a_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "Lt_A_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

# Locked, even with the right password and in any case.
POST {{host}}/api/users/login
{"user": {"email": "Lt_A_{{uid}}@test.com", "password": "password123"}}
HTTP 429
[Asserts]
jsonpath "$.errors.login[0]" == "too many failed attempts, try again later"

POST {{host}}/api/users/login
{"user": {"email": "lt_a_{{uid}}@test.com", "password": "password123"}}
HTTP 429

# Other emails are not affected.
POST {{host}}/api/users/login
{"user": {"email": "lt_b_{{uid}}@test.com", "password": "password123"}}
HTTP 200

# An email nobody registered is throttled the same way.
POST {{host}}/api/users/login
{"user": {"email": "lt_ghost_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_ghost_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_ghost_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_ghost_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_ghost_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 401

POST {{host}}/api/users/login
{"user": {"email": "lt_ghost_{{uid}}@test.com", "password": "wrongpass1"}}
HTTP 429
