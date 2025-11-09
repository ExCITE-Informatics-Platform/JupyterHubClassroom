#!/usr/bin/env python3
"""
Reset user password in NativeAuthenticator
"""
import sys
import bcrypt
import psycopg2
import os

# Load environment
postgres_user = os.environ.get('POSTGRES_USER', 'jupyterhub')
postgres_password = os.environ.get('POSTGRES_PASSWORD', 'changeme')
postgres_db = os.environ.get('POSTGRES_DB', 'jupyterhub')
postgres_host = os.environ.get('POSTGRES_HOST', 'localhost')

if len(sys.argv) != 3:
    print("Usage: reset-password.py <username> <new_password>")
    sys.exit(1)

username = sys.argv[1]
new_password = sys.argv[2]

# Hash the password
password_hash = bcrypt.hashpw(new_password.encode(), bcrypt.gensalt())

# Connect to database
conn = psycopg2.connect(
    host=postgres_host,
    database=postgres_db,
    user=postgres_user,
    password=postgres_password
)

try:
    cur = conn.cursor()

    # Update password
    cur.execute(
        "UPDATE users_info SET password = %s WHERE username = %s",
        (password_hash, username)
    )

    if cur.rowcount == 0:
        print(f"Error: User '{username}' not found")
        sys.exit(1)

    conn.commit()
    print(f"✓ Password reset successfully for user '{username}'")

except Exception as e:
    print(f"Error: {e}")
    conn.rollback()
    sys.exit(1)
finally:
    conn.close()
