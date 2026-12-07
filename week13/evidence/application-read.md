# Application read evidence

**Environment:** MySQL Server 8.0.46 on `127.0.0.1:3307`, database `week13`; WEBDEV2 API on `http://localhost:8081`.
**SQL:** `SELECT id, microchip_number, name, species, breed FROM pet ORDER BY id LIMIT 20`
**SQL rows:**
```text
1	W13-CHIP-001	Clover	Rabbit	Holland Lop
2	W13-CHIP-002	Milo	Cat	Domestic Shorthair
3	W13-CHIP-003	Scout	Dog	Beagle
4	W13-CHIP-004	Poppy	Rabbit	Lionhead
```

**HTTP request:** `GET http://localhost:8081/api/pets?page=0&size=20`
**HTTP status:** 200
**API response:**
```json
{"content":[{"id":1,"microchipNumber":"W13-CHIP-001","name":"Clover","species":"Rabbit","breed":"Holland Lop"},{"id":2,"microchipNumber":"W13-CHIP-002","name":"Milo","species":"Cat","breed":"Domestic Shorthair"},{"id":3,"microchipNumber":"W13-CHIP-003","name":"Scout","species":"Dog","breed":"Beagle"},{"id":4,"microchipNumber":"W13-CHIP-004","name":"Poppy","species":"Rabbit","breed":"Lionhead"}],"empty":false,"first":true,"last":true,"number":0,"numberOfElements":4,"pageable":{"offset":0,"pageNumber":0,"pageSize":20,"paged":true,"sort":{"empty":false,"sorted":true,"unsorted":false},"unpaged":false},"size":20,"sort":{"empty":false,"sorted":true,"unsorted":false},"totalElements":4,"totalPages":1}
```

**Comparison:** PASS — all 4 API rows match the ordered SQL rows field-for-field.
**Credential handling:** `MYSQL_PASSWORD` was supplied to the local process only and is not recorded here.
