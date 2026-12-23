# The ads SDK brings in WorkManager, which creates these classes by name. The
# rules shipped with it keep the classes but not their constructors, so without
# these lines the release build crashes at start.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class * extends androidx.work.InputMerger { <init>(); }
-keep class * extends androidx.work.ListenableWorker {
    <init>(android.content.Context, androidx.work.WorkerParameters);
}
