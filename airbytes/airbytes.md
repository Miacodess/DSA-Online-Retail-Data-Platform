Staging Count
      t      | count 
-------------+-------
 addresses   |   465
 categories  |     8
 customers   |   310
 order_items |  3651
 orders      |  1500
 payments    |  1583
 products    |    48
(7 rows)

shop(source) count
      t      | count 
-------------+-------
 orders      |  1500
 order_items |  3651
(2 rows)

    List of relations
 Schema  |    Name     | Type  |  Owner   
---------+-------------+-------+----------
 staging | addresses   | table | postgres
 staging | categories  | table | postgres
 staging | customers   | table | postgres
 staging | order_items | table | postgres
 staging | orders      | table | postgres
 staging | payments    | table | postgres
 staging | products    | table | postgres
(7 rows)