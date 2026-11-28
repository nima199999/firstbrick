import sqlite3
import subprocess

adb = r'C:\Users\CHAMPION\AppData\Local\Android\sdk\platform-tools\adb.exe'
db = sqlite3.connect('file:phone-debug-latest.sqlite?mode=ro', uri=True)
db.row_factory = sqlite3.Row
for person in db.execute("SELECT p.uuid,p.name,p.phone,p.sync_status,s.remain,s.total_buy,s.total_sell,s.total_pay,s.total_receive FROM person p LEFT JOIN summary s ON s.person_uuid=p.uuid WHERE p.name LIKE '%شهاب%'"):
    print('PERSON', dict(person))
    for role in db.execute('SELECT role,sync_status FROM person_role WHERE person_uuid=?', (person['uuid'],)):
        print('ROLE', dict(role))
    for row in db.execute("SELECT type,pay_method,sync_status,COUNT(*) n,SUM(amount) amount FROM pay WHERE person_uuid=? GROUP BY type,pay_method,sync_status", (person['uuid'],)):
        print('PAY', dict(row))
