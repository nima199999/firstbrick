import sqlite3
import subprocess

adb = r'C:\Users\CHAMPION\AppData\Local\Android\sdk\platform-tools\adb.exe'
data = subprocess.check_output([adb, 'exec-out', 'run-as', 'ir.sam.khesht.khesht', 'cat', 'app_flutter/db.sqlite'])
db = sqlite3.connect(':memory:')
db.deserialize(data)
db.row_factory = sqlite3.Row
for person in db.execute("SELECT p.uuid,p.name,p.phone,p.sync_status,GROUP_CONCAT(r.role) roles FROM person p LEFT JOIN person_role r ON r.person_uuid=p.uuid WHERE p.phone='09121789312' GROUP BY p.uuid"):
    print('PERSON', dict(person))
    for row in db.execute('SELECT * FROM summary WHERE person_uuid=?', (person['uuid'],)):
        print('SUMMARY', dict(row))
    for row in db.execute("SELECT type,pay_method,sync_status,COUNT(*) n,SUM(amount) amount FROM pay WHERE person_uuid=? GROUP BY type,pay_method,sync_status", (person['uuid'],)):
        print('PAYS', dict(row))
    for row in db.execute("SELECT COUNT(*) n,SUM(total) total,SUM(discount) discount FROM invoice WHERE customer_uuid=? AND is_temp=0 AND sync_status!='deleted'", (person['uuid'],)):
        print('INVOICES', dict(row))
    for row in db.execute("SELECT i.is_temp,i.sync_status,d.sync_status detail_status,COUNT(*) n,SUM(d.qty*d.price) value FROM invoice i JOIN invoice_detail d ON d.invoice_uuid=i.uuid WHERE i.customer_uuid=? GROUP BY i.is_temp,i.sync_status,d.sync_status", (person['uuid'],)):
        print('INVOICE_DETAILS', dict(row))
    for row in db.execute("SELECT i.id,i.is_temp,d.qty,d.price,(d.qty*d.price) value FROM invoice i JOIN invoice_detail d ON d.invoice_uuid=i.uuid JOIN ware w ON w.uuid=d.ware_uuid JOIN color c ON c.uuid=d.color_uuid JOIN category ca ON ca.uuid=w.category_uuid JOIN factory f ON f.uuid=ca.factory_uuid WHERE i.customer_uuid=? AND i.is_temp=1", (person['uuid'],)):
        print('TEMP_INCLUDED_BY_DAO', dict(row))
    for row in db.execute("SELECT COUNT(*) n, SUM(qty*price) amount FROM returned WHERE customer_uuid=? AND sync_status!='deleted'", (person['uuid'],)):
        print('CUSTOMER_RETURNS', dict(row))
    for row in db.execute("SELECT COUNT(*) n,SUM(d.qty*d.price) amount FROM submit_detail d JOIN submit s ON s.uuid=d.submit_uuid WHERE d.supplier_uuid=? AND d.sync_status!='deleted' AND s.sync_status!='deleted' AND s.is_temp=0 AND d.ware_house_type>=0", (person['uuid'],)):
        print('PURCHASES', dict(row))
    print('RETURN_SCHEMA', [row['name'] for row in db.execute('PRAGMA table_info(returned)')])
    for row in db.execute("SELECT COUNT(*) n,SUM(r.qty*r.price) amount FROM returned r JOIN submit_detail d ON d.uuid=r.submit_details_uuid JOIN submit s ON s.uuid=d.submit_uuid WHERE d.supplier_uuid=? AND r.sync_status!='deleted' AND d.sync_status!='deleted' AND s.sync_status!='deleted' AND s.is_temp=0 AND d.ware_house_type>=0", (person['uuid'],)):
        print('RETURNS', dict(row))
print('INDEPENDENT_PAIRS', subprocess.check_output([adb, 'exec-out', 'run-as', 'ir.sam.khesht.khesht', 'cat', 'app_flutter/independent_supplier_customer_accounts.json']).decode())
