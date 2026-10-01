package lk.bloodlink.model.entity;

import org.hibernate.engine.spi.SharedSessionContractImplementor;
import org.hibernate.usertype.UserType;
import org.locationtech.jts.geom.Coordinate;
import org.locationtech.jts.geom.GeometryFactory;
import org.locationtech.jts.geom.Point;
import org.locationtech.jts.geom.PrecisionModel;
import org.locationtech.jts.io.WKBReader;
import org.locationtech.jts.io.WKTReader;

import java.io.Serializable;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.Objects;

/**
 * Custom Hibernate 6 UserType for PostgreSQL PostGIS geography(Point, 4326) columns.
 * Safely handles JTS Point, byte[] WKB, hex EWKB string, and WKT text representations.
 */
public class GeographyPointType implements UserType<Point> {

    private static final GeometryFactory GF = new GeometryFactory(new PrecisionModel(), 4326);

    @Override
    public int getSqlType() {
        return Types.OTHER;
    }

    @Override
    public Class<Point> returnedClass() {
        return Point.class;
    }

    @Override
    public boolean equals(Point x, Point y) {
        return Objects.equals(x, y);
    }

    @Override
    public int hashCode(Point x) {
        return x != null ? x.hashCode() : 0;
    }

    @Override
    public Point nullSafeGet(ResultSet rs, int position, SharedSessionContractImplementor session, Object owner) throws SQLException {
        Object val = rs.getObject(position);
        if (val == null) {
            return null;
        }
        if (val instanceof Point p) {
            return p;
        }
        if (val instanceof byte[] bytes) {
            try {
                return (Point) new WKBReader(GF).read(bytes);
            } catch (Exception e) {
                return null;
            }
        }
        String str = val.toString().trim();
        if (str.isEmpty()) {
            return null;
        }
        try {
            // Check if hex WKB string
            if (str.startsWith("0101") || (str.length() >= 32 && str.matches("^[0-9A-Fa-f]+$"))) {
                byte[] bytes = WKBReader.hexToBytes(str);
                return (Point) new WKBReader(GF).read(bytes);
            } else {
                if (str.contains(";")) {
                    str = str.substring(str.indexOf(';') + 1);
                }
                return (Point) new WKTReader(GF).read(str);
            }
        } catch (Exception e) {
            return null;
        }
    }

    @Override
    public void nullSafeSet(PreparedStatement st, Point value, int index, SharedSessionContractImplementor session) throws SQLException {
        if (value == null) {
            st.setNull(index, Types.OTHER);
        } else {
            st.setObject(index, "SRID=4326;POINT(" + value.getX() + " " + value.getY() + ")", Types.OTHER);
        }
    }

    @Override
    public Point deepCopy(Point value) {
        if (value == null) return null;
        return GF.createPoint(new Coordinate(value.getX(), value.getY()));
    }

    @Override
    public boolean isMutable() {
        return false;
    }

    @Override
    public Serializable disassemble(Point value) {
        return value != null ? (value.getX() + "," + value.getY()) : null;
    }

    @Override
    public Point assemble(Serializable cached, Object owner) {
        if (cached instanceof String s) {
            try {
                String[] parts = s.split(",");
                double x = Double.parseDouble(parts[0]);
                double y = Double.parseDouble(parts[1]);
                return GF.createPoint(new Coordinate(x, y));
            } catch (Exception e) {
                return null;
            }
        }
        return null;
    }
}
