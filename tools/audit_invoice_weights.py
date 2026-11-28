import json
import sqlite3

db = sqlite3.connect('file:phone-diagnostic.sqlite?mode=ro', uri=True)
db.row_factory = sqlite3.Row
rows = db.execute('''
WITH sent AS (
 SELECT s.invoice_uuid, d.ware_uuid, COALESCE(d.color_uuid,'') AS color_key,
        SUM(d.qty) AS qty,
        SUM(CASE WHEN d.weight>0 THEN d.weight ELSE d.qty*w.unit_weight END) AS weight
 FROM submit s JOIN submit_detail d ON d.submit_uuid=s.uuid
 JOIN ware w ON w.uuid=d.ware_uuid
 WHERE s.is_temp=0 AND s.sync_status!='deleted' AND d.sync_status!='deleted'
 GROUP BY s.invoice_uuid,d.ware_uuid,COALESCE(d.color_uuid,'')
), lines AS (
 SELECT i.id, i.uuid, p.name, d.qty, w.unit_weight,
        COALESCE(q.qty,0) AS allocated,
        COALESCE(sent.qty,0) AS confirmed,
        COALESCE(sent.weight,0) AS historic_sent_weight
 FROM invoice i JOIN person p ON p.uuid=i.customer_uuid
 JOIN invoice_detail d ON d.invoice_uuid=i.uuid
 JOIN ware w ON w.uuid=d.ware_uuid
 LEFT JOIN sent ON sent.invoice_uuid=i.uuid AND sent.ware_uuid=d.ware_uuid
   AND sent.color_key=COALESCE(d.color_uuid,'')
 LEFT JOIN invoice_delivery_quantity q ON q.invoice_uuid=i.uuid
   AND q.ware_uuid=d.ware_uuid AND q.color_key=COALESCE(d.color_uuid,'')
 WHERE i.is_temp=0 AND i.sync_status!='deleted' AND d.sync_status!='deleted'
)
SELECT id, name, SUM(MAX(qty-allocated,0)) AS remaining_qty,
       SUM(MAX(qty-confirmed,0)*unit_weight) AS confirmed_remaining_weight,
       SUM(qty*unit_weight-historic_sent_weight) AS old_remaining_weight,
       SUM(MAX(qty-allocated,0)*unit_weight) AS corrected_summary_weight
FROM lines GROUP BY uuid
HAVING remaining_qty < 0.000001
 AND (confirmed_remaining_weight > 0.01 OR old_remaining_weight > 0.01)
ORDER BY id
''').fetchall()
print(json.dumps({
    'count': len(rows),
    'corrected_nonzero_count': sum(abs(row['corrected_summary_weight']) > 0.0001 for row in rows),
    'recent_examples': [dict(row) for row in rows[-12:]],
}, ensure_ascii=False, indent=2))
