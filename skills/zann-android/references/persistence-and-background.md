# Persistence, networking, and background work

Data layer boundaries and sync invariants come from `zann-architecture`; this file covers Android
storage, network, and background execution mechanics.

## Room and local storage

- Room DAOs expose `suspend` functions for writes/one-shot reads and `Flow` for observable queries;
  call them from repository/use-case layers, never from composables or main-thread callbacks.
- Export schemas into version control and write explicit migrations for every schema change. Do not
  ship `fallbackToDestructiveMigration()` in release; a damaged/unsupported migration must not
  silently erase user data. Test migrations from representative prior versions.
- Use transactions for multi-step writes that must be atomic; define indexes/unique constraints for
  lookups and idempotency keys. Keep entities internal to the data layer and map to domain models;
  DTO/entity types do not leak to UI.
- Batch large imports/writes, check cancellation between batches, and define merge/conflict policy
  before inserting remote data. Never label locally queued rows as server-confirmed.
- DataStore (typed Preferences or Proto) is for small key-value/settings/preferences with a defined
  schema and corruption/IOException handling; use Room for relational/large data. Do not put secrets
  in plain DataStore/SharedPreferences/DB; use the platform keystore/secure storage solution chosen
  by the app for credentials/tokens.
- Account switches/sign-out must scope or clear user-owned caches, queues, and observers; one
  account's pending work must not enter another session.

## Network, cache, and sync

- Use the repository's established HTTP client/stack (OkHttp/Retrofit/Ktor or app wrapper); do not
  add a second networking stack casually. Configure timeouts and interceptors explicitly; never log
  auth headers, tokens, or sensitive bodies in release or diagnostics.
- Repository APIs are main-safe: switch dispatchers internally (`withContext(Dispatchers.IO)`) for
  blocking/network work and return domain models/error types. Bounded retries with backoff are for
  idempotent operations; repeated delivery must not duplicate purchases/messages/creates.
- Define cache/sync policy together: durable writes, queue ownership, conflict resolution, deletion
  tombstones, retry limits, and replay after reconnection. A conflict must not silently overwrite a
  user's local edit; surface partial-success states truthfully.
- Cancellation must cancel the underlying call where the stack supports it; rethrow
  `CancellationException` and never catch broad errors around structured work.

## WorkManager and background execution

- WorkManager is for deferrable work that must survive process death/reboot and honor constraints
  (network, charging, battery). It is not a replacement for immediate UI/background-thread work and
  not for exact timing.
- Use expedited work (`setExpedited`/quota policy where supported) only for short, important tasks
  and verify API-level quotas. For long-running work use WorkManager foreground info/`setForeground`
  with the correct `foregroundServiceType` and declared permissions (required for API 34+/Android 14
  foreground service types); never start arbitrary background services.
- Use a unique work name/policy for sync that must not duplicate, return `Result.retry()` only for
  retryable failures with bounded backoff, and map permanent failures to `Result.failure()` while
  recording user-visible state. `CoroutineWorker` uses a bounded coroutine scope; respect
  cancellation and clean up.
- Do not rely on background execution while the app is not visible; Android restricts background
  work and starts. Use a foreground service with the correct declared type/notification only for
  user-visible ongoing work, and stop it when done. Verify restrictions against the module's
  `targetSdk`.
- FCM/notifications are delivery hints, not guaranteed data transport: fetch/catch up through the
  repository when a message arrives or is missed; notification permission/denial is handled in the
  UI flow.

```kotlin
// WRONG: destructive migration in release, main-thread database call, no conflict policy
val db = Room.databaseBuilder(context, AppDatabase::class.java, "app.db")
    .fallbackToDestructiveMigration()
    .build()
fun save(item: Item) = db.itemDao().insert(item)

// RIGHT: explicit migration, suspend DAO, idempotent upsert, batched/cancellable import
@Database(entities = [ItemEntity::class], version = 3, exportSchema = true)
abstract class AppDatabase : RoomDatabase() {
    abstract fun itemDao(): ItemDao
}

val MIGRATION_2_3 = object : Migration(2, 3) {
    override fun migrate(db: SupportSQLiteDatabase) {
        db.execSQL("ALTER TABLE items ADD COLUMN note TEXT NOT NULL DEFAULT ''")
    }
}

val db = Room.databaseBuilder(context.applicationContext, AppDatabase::class.java, "app.db")
    .addMigrations(MIGRATION_2_3)
    .build()

@Dao
interface ItemDao {
    @Upsert
    suspend fun upsert(item: ItemEntity)
}
```

`AppDatabase`, `ItemDao`, `ItemEntity`, and `MIGRATION_2_3` are illustrative; keep Room setup in the
data/DI layer and migrations covered by tests.
