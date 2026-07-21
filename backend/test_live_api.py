import requests

# 1. Login
login_data = {
    "email": "admin@baropulse.com",
    "password": "baropulseadmin"
}
res = requests.post("http://127.0.0.1:8000/api/admin/auth/login/", json=login_data)
if res.status_code != 200:
    print("Login failed:", res.status_code, res.text)
    exit(1)

token = res.json()["tokens"]["access"]
headers = {"Authorization": f"Bearer {token}"}

# 2. Get Users
res2 = requests.get("http://127.0.0.1:8000/api/admin/users/", headers=headers)
print("Users GET:", res2.status_code)
if res2.status_code != 200:
    print(res2.text)

# 3. Get Users with is_active
res3 = requests.get("http://127.0.0.1:8000/api/admin/users/?is_active=true", headers=headers)
print("Users active GET:", res3.status_code)
if res3.status_code != 200:
    print(res3.text)

