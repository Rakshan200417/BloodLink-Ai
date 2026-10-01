-- PostGIS Mock / Compatibility types and functions for Windows PostgreSQL 18
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'geography') THEN
        CREATE DOMAIN geography AS text;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'geometry') THEN
        CREATE DOMAIN geometry AS text;
    END IF;
END $$;

CREATE OR REPLACE FUNCTION ST_SetSRID(geom text, srid integer) RETURNS text AS $$
BEGIN
    RETURN geom;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

CREATE OR REPLACE FUNCTION ST_MakePoint(x double precision, y double precision) RETURNS text AS $$
BEGIN
    RETURN 'POINT(' || x || ' ' || y || ')';
END;
$$ LANGUAGE plpgsql IMMUTABLE;

CREATE OR REPLACE FUNCTION ST_DWithin(geom1 text, geom2 text, dist double precision) RETURNS boolean AS $$
BEGIN
    RETURN true;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

CREATE OR REPLACE FUNCTION ST_Distance(geom1 text, geom2 text) RETURNS double precision AS $$
BEGIN
    RETURN 5000.0;
END;
$$ LANGUAGE plpgsql IMMUTABLE;
