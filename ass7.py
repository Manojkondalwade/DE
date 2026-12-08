import mysql.connector as m

c=m.connect(host="localhost",user="root",password = "root")
q=c.cursor()
q.execute("CREATE DATABASE IF NOT EXISTS DB")
q.execute("USE DB")
q.execute("CREATE TABLE IF NOT EXISTS S(ID INT PRIMARY KEY , NAME VARCHAR(60))")


while True:
    x=input("1.insert 2.show 3.search 4.update 5.delete 6.exit")
    if x=='1':
        i,n=int(input("enter id ")),input("enter name ")
        q.execute("INSERT INTO s VALUES(%s,%s)",(i,n))
    elif x=='2':
        q.execute("SELECT * FROM s ")
        print(q.fetchall())
    elif x=='3':
         i=int(input("enter id "))
         q.execute("SELECT * FROM s WHERE id=%s",(i,))
         print(q.fetchall())
    elif x=='4':
        i,n=int(input("enter id ")),input("entEr NEW  name ")
        q.execute("UPDATE s SET NAME = %s WHERE ID=%s",(n,i))
    elif x=='5':
        i=int(input("enter id "))
        q.execute("DELETE  FROM s WHERE id=%s",(i,))
    elif x=='6':
        break

c.close()
               