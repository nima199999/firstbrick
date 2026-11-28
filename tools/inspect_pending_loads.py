import json
import sqlite3

db = sqlite3.connect('file:phone-diagnostic.sqlite?mode=ro', uri=True)
db.row_factory = sqlite3.Row
for person in db.execute("SELECT uuid,name FROM person WHERE name LIKE '%مهدیه%'"):
    print(json.dumps(dict(person), ensure_ascii=False))
    for row in db.execute('''
        SELECT i.id, d.qty, d.ware_uuid, d.color_uuid,
          (SELECT SUM(sd.qty) FROM submit s JOIN submit_detail sd ON sd.submit_uuid=s.uuid
           WHERE s.invoice_uuid=i.uuid AND s.is_temp=0 AND s.sync_status!='deleted'
             AND sd.sync_status!='deleted' AND sd.ware_uuid=d.ware_uuid
             AND COALESCE(sd.color_uuid,'')=COALESCE(d.color_uuid,'')) AS confirmed
        FROM invoice i JOIN invoice_detail d ON d.invoice_uuid=i.uuid
        WHERE i.customer_uuid=? AND i.sync_status!='deleted' AND d.sync_status!='deleted'
    ''', (person['uuid'],)):
        print(json.dumps(dict(row), ensure_ascii=False))
    for row in db.execute('''
        SELECT i.id, i.is_archive, i.is_temp AS invoice_temp, i.sync_status AS invoice_status,
               i.remain_weight, s.uuid, s.is_temp, s.sync_status, s.driver_uuid,
               s.is_by_customer, s.weight, SUM(d.qty) AS qty,
               GROUP_CONCAT(d.sync_status) AS item_status
        FROM invoice i JOIN submit s ON s.invoice_uuid=i.uuid
        JOIN submit_detail d ON d.submit_uuid=s.uuid
        WHERE i.customer_uuid=? AND s.is_temp=1
        GROUP BY s.uuid
    ''', (person['uuid'],)):
        print(json.dumps(dict(row), ensure_ascii=False))
