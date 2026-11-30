import mysql.connector
from mysql.connector import Error


def probar_conexion():
  try:
    conexion = mysql.connector.connect(
        host="localhost",
        port=3306,
        user="root",
        password="diealf230206",
    )

    if conexion.is_connected():
      servidor_info = conexion.get_server_info()
      cursor = conexion.cursor()
      cursor.execute("SELECT DATABASE();")
      bd_actual = cursor.fetchone()
      print(f"Conexión exitosa a MySQL Server versión: {servidor_info}")
      print(f"Base de datos seleccionada: {bd_actual}")
      cursor.close()
      conexion.close()
  except Error as e:
    print(f"Error al conectar a MySQL: {e}")


if __name__ == "__main__":
  probar_conexion()