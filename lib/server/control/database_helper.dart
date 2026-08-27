import 'package:flutter/cupertino.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    //print("📦 database getter 호출");

    // if (_database != null) {
    //   //print("📦 기존 Database 반환");
    //   return _database!;
    // }
    if (_database == null) {
      print("📦 DB Open 시작");
      _database = await _initDB('etc.db');
      print("📦 DB Open 완료");

      print("📦 kDebugMode = $kDebugMode");
      //kDebugMode     // flutter run (디버그)
      //kProfileMode   // profile
      //kReleaseMode   // flutter build apk (릴리즈)
      if (kDebugMode) {
        await _patchDB(_database!);
      }
    }

    return _database!;
  }

  // 초기화.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // 🔥 [임시 추가] 기존 DB 파일을 완전히 삭제해서 초기화를 강제함
    //await deleteDatabase(path);
    //await db.execute("DROP TABLE IF EXISTS todos");

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // 개발에서만 사용함. uuid는 버전 4에 잘 올려놓토록 한다.
  // 거의 개발용임...
  static const schemaPatchVersion  = "202607291320";
  Future<void> _patchDB(Database db) async {
    print('🔧 Patch DB');

    // 패치 버전 확인
    final rs = await db.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['schema_patch'],
      limit: 1,
    );

    // 이미 동일한 패치가 적용되어 있으면 종료
    if (rs.isNotEmpty && rs.first['value'] == schemaPatchVersion ) {
      print('✅ Patch Skip ($schemaPatchVersion )');
      return;
    }

    final cols = await db.rawQuery("PRAGMA table_info(chagebu)");

    bool has(String name) =>
        cols.any((e) => e['name'] == name);

    if (!has('uuid')) {
      await db.execute("ALTER TABLE chagebu ADD COLUMN uuid TEXT");
      print(' + uuid');
    }

    // 패치 버전 저장
    await db.insert(
      'app_settings',
      {
        'key': 'schema_patch',
        'value': schemaPatchVersion,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    print('✅ Patch Complete ($schemaPatchVersion)');

  }


  Future<void> _upgradeDB(
      Database db,
      int oldVersion,
      int newVersion
      ) async {

    debugPrint(
        "DB Upgrade $oldVersion -> $newVersion"
    );

    //
    if(oldVersion < 2) {
      await db.execute('''
        CREATE TABLE time_table (
          sn INTEGER PRIMARY KEY AUTOINCREMENT,
          uuid TEXT NOT NULL UNIQUE,
          userid TEXT NOT NULL,
          time TEXT NOT NULL,
          title TEXT NOT NULL,
          memo TEXT,
  
          mon INTEGER DEFAULT 1,
          tue INTEGER DEFAULT 1,
          wed INTEGER DEFAULT 1,
          thu INTEGER DEFAULT 1,
          fri INTEGER DEFAULT 1,
          sat INTEGER DEFAULT 1,
          sun INTEGER DEFAULT 1,
  
          alarm_yn INTEGER DEFAULT 1,
  
          sort_order INTEGER DEFAULT 0,
          create_dttm TIMESTAMP DEFAULT CURRENT_TIMESTAMP
  
        )
      ''');
    }

    //
    if(oldVersion < 3) {
      // 하루일과 실행 기록
      await db.execute('''
        CREATE TABLE time_table_logs (
          sn INTEGER PRIMARY KEY AUTOINCREMENT,
          uuid TEXT NOT NULL,
          userid TEXT NOT NULL,
          execute_date TEXT NOT NULL,
          status INTEGER DEFAULT 0,
          done_dttm TEXT,
          create_dttm TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
      ''');
    }

    // ============================
    // v4 : 차계부
    // ============================
    if (oldVersion < 4) {
      // 혹시 만들다 실패했을 경우를 대비
      //await db.execute('DROP TABLE IF EXISTS chagebu');

      await db.execute('''
        CREATE TABLE chagebu (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          
          uuid TEXT NOT NULL UNIQUE,
          
          user_id TEXT,
          user_email NOT NULL,
          car_nm TEXT NOT NULL,
    
          dt TEXT,
          dttm TEXT NOT NULL,
    
          div TEXT NOT NULL,
          div2 TEXT,
    
          unit_price INTEGER DEFAULT 0,
          price INTEGER DEFAULT 0,
    
          km REAL DEFAULT 0,
    
          loc TEXT,
          remk TEXT,
          
          sync_yn TEXT NOT NULL DEFAULT 'N',
          sync_dt TEXT,
    
          update_dt TEXT,
          create_dt TEXT
        )
      ''');

          // 조회용 인덱스
          await db.execute(
              'CREATE INDEX idx_chagebu_dt ON chagebu(dt)'
          );

          await db.execute(
              'CREATE INDEX idx_chagebu_car ON chagebu(car_nm)'
          );

          await db.execute(
              'CREATE INDEX idx_chagebu_email ON chagebu(user_email)'
          );

          // 기존 MariaDB PK와 동일한 중복 방지
          await db.execute('''
            CREATE UNIQUE INDEX idx_chagebu_unique
            ON chagebu(
              user_email,
              car_nm,
              dttm,
              div
            )
          ''');
    }

    // 델리트 버퍼
    if (oldVersion < 5) {
      // 혹시 만들다 실패했을 경우를 대비
      //await db.execute('DROP TABLE IF EXISTS chagebu');

      await db.execute('''
        CREATE TABLE chagebu_delete_queue (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uuid TEXT,
          user_email TEXT NOT NULL,
          car_nm TEXT NOT NULL,
          dttm TEXT NOT NULL,
          div TEXT NOT NULL,
          delete_dt TEXT NOT NULL,
          sync_yn TEXT NOT NULL DEFAULT 'N'
        );
      ''');

    }

  }



  //
  Future _createDB(Database db, int version) async {
    // ⭐ [추가] Hive 대체용 설정 테이블
    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT 
      )
    ''');

    // 1. 공간 테이블 생성
    await db.execute('''
      CREATE TABLE loc (
        sn INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL UNIQUE,
        user_email TEXT NOT NULL,
        loc1 TEXT NOT NULL,
        loc2 TEXT,
        memo TEXT,
        sync_yn TEXT DEFAULT 'N',
        del_yn TEXT DEFAULT 'N',
        create_dttm TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // 2. 물건 테이블 생성
    await db.execute('''
      CREATE TABLE items (
        sn INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        category TEXT,
        loc_sn INTEGER,
        owner_email TEXT NOT NULL,
        holder_email TEXT NOT NULL,
        ea INTEGER NOT NULL DEFAULT 1,
        buy_dttm TEXT,
        memo TEXT,
        img_path TEXT,
        del_yn TEXT DEFAULT 'N', -- 🗑️ 삭제 여부 추가
        sync_yn TEXT DEFAULT 'N',
        create_dttm TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (loc_sn) REFERENCES loc (sn) ON DELETE SET NULL
      )
    ''');

    // 3. 데일리 로그 테이블 추가 (오늘의 메모)
    await db.execute('''
      CREATE TABLE daily_logs (
        sn INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL UNIQUE,
        userid TEXT NOT NULL,   -- 💡 MariaDB의 userid 대응
        date TEXT NOT NULL,
        memo TEXT,
        med_time1 TEXT,      -- 💊 추가: 약 복용 시간 (예: '14:30')
        med_time2 TEXT,      -- 💊 추가: 약 복용 시간 (예: '14:30')
        med_time3 TEXT,      -- 💊 추가: 약 복용 시간 (예: '14:30')
        weather TEXT,       -- (필요시 추가)
        mood TEXT,          -- (필요시 추가)
        expense_data TEXT,
        create_dttm TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(date, userid)
      )
    ''');

    // 지출 테이블
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        log_uuid TEXT NOT NULL, -- daily_logs의 uuid와 매칭
        item TEXT,
        price INTEGER,
        FOREIGN KEY(log_uuid) REFERENCES daily_logs(uuid) ON DELETE CASCADE
      )
    ''');

    // 4. 투두 리스트 테이블 추가 (나중에 대비)
    await db.execute('''
      CREATE TABLE todos (
        sn INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL UNIQUE,          -- 서버 동기화용 고유 키
        userid TEXT NOT NULL,               -- 사용자 ID (gv.userId)
        content TEXT NOT NULL,              -- 할 일 내용 (MariaDB의 todo)
        is_done INTEGER DEFAULT 0,          -- 0: 미완료, 1: 완료 (MariaDB의 chk)
        
        date TEXT NOT NULL,                 -- 기준 날짜 (YYYY-MM-DD)
        start_time TEXT,                    -- 시작 시간 (HH:mm)
        end_time TEXT,                      -- 종료 시간 (HH:mm)
        
        priority INTEGER DEFAULT 0,         -- 우선순위 (MariaDB의 lev)
        category TEXT DEFAULT '일반',        -- 그룹/카테고리 (MariaDB의 grp)
        
        done_dttm TEXT,                     -- 완료 처리된 실제 시각
        create_dttm TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // 초기 데이터 (기본 위치)
    await db.insert('loc', {
      'uuid': const Uuid().v4(),
      'user_email': 'cargotmon@gmail.com',
      'loc1': '미지정',
      'loc2': '기본위치',
      'del_yn': 'N',
      'sync_yn': 'N'
    });



  }
  // del_yn TEXT DEFAULT 'N',

  // 모든 설정값 가져오기 (초기 로딩용)
  Future<List<Map<String, dynamic>>> getAllSettings() async {
    final db = await instance.database;
    return await db.query('app_settings');
  }

  // 특정 설정값 저장/수정
  Future<void> saveSetting(String key, String value) async {
    final db = await instance.database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // 모든 아이템과 해당 장소명을 JOIN해서 가져오기
  Future<List<Map<String, dynamic>>> getItemsWithLoc33() async {
    final db = await instance.database;
    return await db.rawQuery('''
        SELECT i.*, l.uuid AS loc_uuid, l.loc1, l.loc2 
        FROM items i 
        LEFT JOIN loc l ON i.loc_sn = l.sn
        WHERE i.del_yn = 'N' 
        ORDER BY i.create_dttm DESC
      ''');
  }
  Future<List<Map<String, dynamic>>> getItemsWithLoc() async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT i.*, l.uuid AS loc_uuid, l.loc1, l.loc2 
      FROM items i 
      LEFT JOIN loc l ON i.loc_sn = l.sn
      WHERE (i.del_yn = 'N' OR i.del_yn IS NULL OR i.del_yn = '') -- 💡 기존 데이터 누락 방지
      ORDER BY i.create_dttm DESC
    ''');
  }

  // 장소 이름을 확인하여 있으면 연결, 없으면 생성 후 아이템 저장/수정
  Future<int> saveItemWithLocName({
    required Map<String, dynamic> itemData,
    required String locName,
  }) async {
    final db = await instance.database;

    return await db.transaction((txn) async {
      // 1. 장소(loc) 처리
      final List<Map<String, dynamic>> existingLoc = await txn.query(
        'loc',
        where: 'loc1 = ?',
        whereArgs: [locName.trim()],
      );

      int locSn;
      if (existingLoc.isNotEmpty) {
        locSn = existingLoc.first['sn'];
      } else {
        locSn = await txn.insert('loc', {
          'uuid': const Uuid().v4(),
          'user_email': itemData['owner_email'],
          'loc1': locName.trim(),
          'sync_yn': 'N'
        });
      }

      // 2. 데이터 복사 및 sn 처리 (수정 시 UNIQUE 에러 방지)
      final Map<String, dynamic> finalData = Map<String, dynamic>.from(itemData);
      finalData['loc_sn'] = locSn;
      finalData['sync_yn'] = 'N'; // 변경 발생 시 미동기 상태로

      if (finalData.containsKey('sn') && finalData['sn'] != null) {
        // 수정(Update) 로직
        int sn = finalData['sn'];
        return await txn.update(
          'items',
          finalData,
          where: 'sn = ?',
          whereArgs: [sn],
        );
      } else {
        // 신규 저장(Insert) 로직
        if (finalData['uuid'] == null) finalData['uuid'] = const Uuid().v4();
        return await txn.insert('items', finalData);
      }
    });
  }

  // 서버로 보낼 미동기 아이템 리스트 추출
  Future<List<Map<String, dynamic>>> getUnsyncedItems() async {
    final db = await instance.database;
    return await db.query('items', where: 'sync_yn = ?', whereArgs: ['N']);
  }

  // 서버로 보낼 미동기 장소 리스트 추출
  Future<List<Map<String, dynamic>>> getUnsyncedLocations() async {
    final db = await instance.database;
    return await db.query('loc', where: 'sync_yn = ?', whereArgs: ['N']);
  }

  // 동기화 완료 마킹 (아이템)
  Future<void> markItemsAsSynced(List<String> uuids) async {
    final db = await instance.database;
    await db.update('items', {'sync_yn': 'Y'},
        where: 'uuid IN (${uuids.map((_) => '?').join(', ')})',
        whereArgs: uuids);
  }

  // 동기화 완료 마킹 (장소)
  Future<void> markLocsAsSynced(List<String> uuids) async {
    final db = await instance.database;
    await db.update('loc', {'sync_yn': 'Y'},
        where: 'uuid IN (${uuids.map((_) => '?').join(', ')})',
        whereArgs: uuids);
  }

  // --- 삭제 기능 ---
  Future<int> deleteItem(int sn) async {
    final db = await instance.database;
    return await db.delete('items', where: 'sn = ?', whereArgs: [sn]);
  }

  // 단순 아이템 저장 (기존 코드 호환용)
  Future<int> insertItem(Map<String, dynamic> row) async {
    final db = await instance.database;

    // 맵을 수정 가능하도록 복사
    final Map<String, dynamic> data = Map<String, dynamic>.from(row);

    // UUID가 없으면 생성
    if (data['uuid'] == null) data['uuid'] = const Uuid().v4();

    // DB에 insert
    return await db.insert('items', data);
  }

  // 특정 아이템 정보 업데이트 (sn 기준)
  Future<int> updateItem(Map<String, dynamic> row) async {
    final db = await instance.database;

    // 맵 복사 후 수정
    final Map<String, dynamic> data = Map<String, dynamic>.from(row);
    data['sync_yn'] = 'N'; // 수정 시 다시 미동기 상태로 변경

    return await db.update(
      'items',
      data,
      where: 'sn = ?',
      whereArgs: [data['sn']],
    );
  }

  // database_helper.dart 내 추가
  Future<int> deleteLocation(int sn) async {
    final db = await instance.database;
    return await db.update(
      'loc',
      {'del_yn': 'Y', 'sync_yn': 'N'},
      where: 'sn = ?',
      whereArgs: [sn],
    );
  }

  // 서버 데이터를 로컬 DB에 병합 (UUID 기준)
  Future<void> syncServerToLocal(List<dynamic> serverItems, List<dynamic> serverLocs) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      // 1. 장소(loc) 복구
      for (var loc in serverLocs) {
        await txn.insert(
          'loc',
          {...loc, 'sync_yn': 'Y'}, // 서버 데이터이므로 싱크 완료 상태로 저장
          conflictAlgorithm: ConflictAlgorithm.replace, // UUID 중복 시 덮어쓰기
        );
      }

      // 2. 물건(items) 복구
      for (var item in serverItems) {
        await txn.insert(
          'items',
          {...item, 'sync_yn': 'Y'},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  // 💡 [추가] 자동완성 및 조회를 위한 장소 목록 가져오기
  Future<List<Map<String, dynamic>>> getLocations() async {
    final db = await instance.database;
    return await db.query('loc', where: "del_yn = 'N'");
  }


  // 타입테이블 관련.
  // 시간표 전체 조회
  Future<List<Map<String, dynamic>>> getTimeTables() async {
    final db = await instance.database;

    return await db.query(
      'time_table',
      orderBy: 'time ASC',
    );
  }

  // 시간표추가
  // 시간표 추가
  Future<int> insertTimeTable(
      Map<String, dynamic> data,
      ) async {

    final db = await instance.database;

    return await db.insert(
      'time_table',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  // 시간표 수정
  Future<int> updateTimeTable(
      Map<String, dynamic> data,
      ) async {

    final db = await instance.database;

    return await db.update(
      'time_table',
      data,
      where: 'sn = ?',
      whereArgs: [
        data['sn']
      ],
    );
  }

  // 시간표 삭제
  Future<int> deleteTimeTable(int sn) async {

    final db = await instance.database;

    return await db.delete(
      'time_table',
      where: 'sn = ?',
      whereArgs: [sn],
    );
  }

  // 알람 호출용.
  Future<List<Map<String, dynamic>>> getAlarmTimeTables() async {
    final db = await instance.database;

    return await db.query(
      'time_table',
      where: 'alarm_yn = ?',
      whereArgs: [1],
    );

  }

  // 알람 활성화/비활성화.
  Future<void> updateAlarmStatus(int id, bool isEnabled) async {
    final db = await instance.database; // 사용 중인 DB 인스턴스
    await db.update(
      'time_table',
      {'is_enabled': isEnabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }


  // 타임테이블 시간표에 수행이력 남기기 위함. 하루에 두번 이상 못남기도록 함.
  Future<void> insertTimeTableLog(
      Map<String,dynamic> data
      ) async {

    final db = await database;

    await db.insert(
      'time_table_logs',
      data,
      conflictAlgorithm:
      ConflictAlgorithm.ignore,
    );

  }


  Future<List<Map<String,dynamic>>> getTimeTableLogs(
      String date,
      String userid
      ) async {

    final db = await instance.database;


    final sql = '''
SELECT
    t.uuid,
    t.title,
    t.time,
    t.memo,
    IFNULL(l.status,0) AS status,
    l.done_dttm,
    l.execute_date
FROM time_table t
LEFT JOIN (
    SELECT
        uuid,
        status,
        done_dttm,
        execute_date,
        ROW_NUMBER() OVER(
            PARTITION BY uuid
            ORDER BY done_dttm DESC
        ) AS rn
    FROM time_table_logs
    WHERE execute_date = ?
) l
ON t.uuid = l.uuid
AND l.rn = 1
WHERE t.userid = ?
ORDER BY t.time
''';


    debugPrint("========== SQL ==========");
    debugPrint(sql);
    debugPrint("date = $date");
    debugPrint("userid = $userid");
    debugPrint("=========================");



    final result = await db.rawQuery(
      sql,
      [
        date,
        userid,
      ],
    );


    debugPrint("조회 건수 = ${result.length}");

    for(final row in result){
      debugPrint(
          "${row['title']} / status=${row['status']} / done=${row['done_dttm']}"
      );
    }


    return result;

  }


  Future<List<Map<String,dynamic>>> getTimeTableLogs_BACKUP(
      String userid
      ) async {

    final db = await database;


    return await db.rawQuery('''

    SELECT
    t.uuid,
    t.title,
    t.time,
    t.memo,

    l.uuid AS log_uuid,
    l.execute_date,
    l.status,
    l.done_dttm

FROM time_table t

LEFT JOIN time_table_logs l
ON t.uuid = l.uuid

WHERE t.userid = ?

ORDER BY t.time


  ''', [

      userid,

    ]);


  }


  // 클로징.
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }



}
