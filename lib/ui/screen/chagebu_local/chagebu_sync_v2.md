# 차계부 Sync V2 설계

작성일 : 2026-07-29

---

# 현재 구조 (V1)

SQLite(Local)를 기준으로 사용한다.

```
MariaDB
    ↑
 Upload

SQLite(Local)
    ↓
 Download
```

실제 흐름

```
syncUpload()
    ↓
syncDelete()
    ↓
syncDownload()
```

## Upload

SQLite

```
sync_yn = 'N'
```

인 데이터만

```
save_chagebu.php
```

로 전송한다.

성공하면

```
sync_yn = 'Y'
sync_dt = 현재시간
```

으로 변경한다.

---

## Delete

삭제 시

바로 서버를 호출하지 않는다.

```
chagebu_delete_queue
```

에 저장한다.

Sync 시

```
syncDelete()
```

에서

```
delete_chagebu.php
```

를 호출한다.

성공하면

버퍼를 삭제한다.

---

## Download

현재는

```
get_chagebu_sync.php
```

가

전체 데이터를 내려준다.

Flutter는

PK

```
user_email
car_nm
dttm
div
```

기준으로

존재하면 UPDATE

없으면 INSERT

한다.

즉

매 Sync마다

전체 데이터를

무지성 UPDATE 하는 방식이다.

장점

- 구현이 단순
- 안정적

단점

- 데이터가 많아질수록 느려짐
- 삭제 반영이 어려움

---

# 향후 구조 (V2)

MariaDB에는

```
chagebu_history
```

테이블이 이미 존재한다.

구조

```
SN
IUD
IUD_DATE
...
```

IUD 종류

```
I
U1
U2
D
```

의미

```
I
신규

U1
수정 이전

U2
수정 이후

D
삭제
```

SN은 AUTO_INCREMENT 이므로

증분 Sync Key로 사용한다.

---

# Sync 방식

SQLite에

설정 테이블 추가

예)

```
app_setting
-----------------------
key
value
```

예시

```
chagebu_last_sn
1266
```

---

Sync 순서

```
syncUpload()

↓

syncDelete()

↓

get_chagebu_history.php
(last_sn)

↓

SQLite 반영

↓

last_sn 저장
```

---

History 처리

I

```
INSERT
```

U1

```
무시
```

U2

```
UPDATE
```

D

```
DELETE
```

---

PHP

```
SELECT *
FROM chagebu_history
WHERE SN > :last_sn
ORDER BY SN
```

만 조회한다.

---

최초 설치

```
last_sn = 0
```

이면

전체 History를 적용한다.

이후에는

변경분만 받는다.

---

# 장점

20년치 데이터를

매번 받지 않는다.

수정

삭제

신규

모두

History만으로 처리 가능하다.

Sync 속도가 매우 빨라진다.

---

# 현재 TODO

- 현재 V1 안정화
- Upload 검증
- Delete 검증
- 배포
- 사용자 테스트

이후

V2(History 기반 증분 Sync) 적용 예정

---

작성자 메모

현재 구조는 충분히 안정적이다.

성능 최적화는

V2에서 진행한다.

V1을 먼저 완성한 후

History 기반 Sync로 전환한다.