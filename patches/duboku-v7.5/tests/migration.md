# Run the on-disk migration regression

Use a JDK and Python 3. From the patch directory, put the two pinned Maven Central jars outside the checkout. The test checks both SHA-256 digests before compilation.

```sh
export DUBOKU_TEST_JARS="$HOME/.cache/duboku-test-jars"
mkdir -p "$DUBOKU_TEST_JARS"
curl -fSL https://repo.maven.apache.org/maven2/com/vaadin/external/google/android-json/0.0.20131108.vaadin1/android-json-0.0.20131108.vaadin1.jar -o "$DUBOKU_TEST_JARS/android-json-0.0.20131108.vaadin1.jar"
curl -fSL https://repo.maven.apache.org/maven2/org/xerial/sqlite-jdbc/3.42.0.0/sqlite-jdbc-3.42.0.0.jar -o "$DUBOKU_TEST_JARS/sqlite-jdbc-3.42.0.0.jar"
```

For offline runs, point DUBOKU_TEST_JARS at the preloaded directory and run the command below. Without the variable, the normal suite skips this test. An explicitly configured missing or changed jar fails the test.

```sh
python3 tests/test_sync_review_fixes.py SyncReviewFixesRuntimeTest.test_legacy_migration_on_disk
```

The JVM runs the production stores with Android JSON and SQLite JDBC. Python reopens the temporary database read-only before cleanup. The Android context and preferences are simulated, so this does not test preference durability after process death.
