package android.database.sqlite;

import android.database.Cursor;
import java.sql.*;
import java.util.ArrayList;

// File-backed adapter for the subset of Android SQLite used by migrateLegacy.
public class SQLiteDatabase {
    private final Connection db;
    private boolean successful;

    public SQLiteDatabase() {
        try { db = DriverManager.getConnection("jdbc:sqlite:clock.db"); }
        catch (SQLException e) { throw new IllegalStateException(e); }
    }

    private PreparedStatement prepare(String sql, Object[] args) throws SQLException {
        PreparedStatement statement = db.prepareStatement(sql);
        if (args != null) {
            for (int i = 0; i < args.length; i++) statement.setObject(i + 1, args[i]);
        }
        return statement;
    }

    public void execSQL(String sql) { execSQL(sql, null); }
    public void execSQL(String sql, Object[] args) {
        try (PreparedStatement statement = prepare(sql, args)) { statement.execute(); }
        catch (SQLException e) { throw new IllegalStateException(e); }
    }

    public Cursor rawQuery(String sql, String[] args) {
        ArrayList<Object[]> rows = new ArrayList<>();
        try (PreparedStatement statement = prepare(sql, args);
             ResultSet result = statement.executeQuery()) {
            int count = result.getMetaData().getColumnCount();
            while (result.next()) {
                Object[] row = new Object[count];
                for (int i = 0; i < count; i++) row[i] = result.getObject(i + 1);
                rows.add(row);
            }
        } catch (SQLException e) { throw new IllegalStateException(e); }
        return new Cursor() {
            int position = -1;
            public boolean moveToFirst() { position = 0; return !rows.isEmpty(); }
            public boolean moveToNext() { return ++position < rows.size(); }
            public String getString(int i) { return (String) rows.get(position)[i]; }
            public long getLong(int i) { return ((Number) rows.get(position)[i]).longValue(); }
            public void close() {}
        };
    }

    public void beginTransaction() { successful = false; execSQL("BEGIN"); }
    public void setTransactionSuccessful() { successful = true; }
    public void endTransaction() { execSQL(successful ? "COMMIT" : "ROLLBACK"); }
    public void close() {
        try { db.close(); }
        catch (SQLException e) { throw new IllegalStateException(e); }
    }
}
