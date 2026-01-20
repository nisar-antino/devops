import os
import time
import psycopg2
from flask import Flask, request, jsonify

app = Flask(__name__)

# Database connection parameters
DB_HOST = os.environ.get("DB_HOST", "db")
DB_NAME = os.environ.get("DB_NAME", "appdb")
DB_USER = os.environ.get("DB_USER", "user")
DB_PASS = os.environ.get("DB_PASS", "password")

def get_db_connection():
    conn = None
    retries = 5
    while retries > 0:
        try:
            conn = psycopg2.connect(
                host=DB_HOST,
                database=DB_NAME,
                user=DB_USER,
                password=DB_PASS
            )
            return conn
        except psycopg2.OperationalError:
            retries -= 1
            print(f"Database unavailable, creating retry {5-retries}/5...")
            time.sleep(2)
    return None

def init_db():
    conn = get_db_connection()
    if conn:
        cur = conn.cursor()
        cur.execute('CREATE TABLE IF NOT EXISTS tasks (id SERIAL PRIMARY KEY, title VARCHAR(100), completed BOOLEAN DEFAULT FALSE);')
        conn.commit()
        cur.close()
        conn.close()
    else:
        print("Could not connect to database to initialize.")

# Initialize DB on startup
init_db()

@app.route('/')
def home():
    return jsonify({"message": "Secure-CRUD App is Running!", "status": "healthy"})

@app.route('/tasks', methods=['GET'])
def get_tasks():
    conn = get_db_connection()
    if not conn:
        return jsonify({"error": "Database connection failed"}), 500
    cur = conn.cursor()
    cur.execute('SELECT * FROM tasks;')
    tasks = cur.fetchall()
    cur.close()
    conn.close()
    
    # Format tasks
    task_list = [{"id": t[0], "title": t[1], "completed": t[2]} for t in tasks]
    return jsonify(task_list)

@app.route('/tasks', methods=['POST'])
def create_task():
    data = request.get_json()
    if not 'title' in data:
        return jsonify({"error": "Title is required"}), 400
    
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute('INSERT INTO tasks (title) VALUES (%s) RETURNING id;', (data['title'],))
    new_id = cur.fetchone()[0]
    conn.commit()
    cur.close()
    conn.close()
    
    return jsonify({"id": new_id, "title": data['title'], "completed": False}), 201

@app.route('/tasks/<int:id>', methods=['PUT'])
def update_task(id):
    data = request.get_json()
    conn = get_db_connection()
    cur = conn.cursor()
    
    if 'completed' in data:
        cur.execute('UPDATE tasks SET completed = %s WHERE id = %s;', (data['completed'], id))
    
    if 'title' in data:
        cur.execute('UPDATE tasks SET title = %s WHERE id = %s;', (data['title'], id))
        
    conn.commit()
    cur.close()
    conn.close()
    return jsonify({"message": "Task updated"})

@app.route('/tasks/<int:id>', methods=['DELETE'])
def delete_task(id):
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute('DELETE FROM tasks WHERE id = %s;', (id,))
    conn.commit()
    cur.close()
    conn.close()
    return jsonify({"message": "Task deleted"})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
