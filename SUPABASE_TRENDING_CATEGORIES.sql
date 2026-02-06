-- Trending Categories Function
-- Calculates trending categories based on fact count and recent engagement
-- Run this in your Supabase SQL Editor

-- Function to get trending categories
CREATE OR REPLACE FUNCTION get_trending_categories(limit_count INTEGER DEFAULT 10)
RETURNS TABLE (
    category_name TEXT,
    topic_id TEXT,
    icon_name TEXT,
    is_premium BOOLEAN,
    is_featured BOOLEAN,
    fact_count BIGINT,
    recent_views BIGINT,
    recent_likes BIGINT,
    trending_score NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    WITH category_stats AS (
        SELECT 
            f.category,
            COUNT(DISTINCT f.id) AS fact_count,
            COALESCE(SUM(CASE 
                WHEN e.viewed_at >= NOW() - INTERVAL '7 days' 
                THEN 1 ELSE 0 
            END), 0) AS recent_views,
            COALESCE(SUM(CASE 
                WHEN e.liked_at >= NOW() - INTERVAL '7 days' 
                THEN 1 ELSE 0 
            END), 0) AS recent_likes
        FROM facts f
        LEFT JOIN fact_engagement e ON f.id = e.fact_id
        WHERE f.is_active = true
          AND f.category IS NOT NULL
        GROUP BY f.category
    ),
    trending_scores AS (
        SELECT 
            cs.category,
            cs.fact_count,
            cs.recent_views,
            cs.recent_likes,
            -- Trending score: fact count (40%) + recent views (40%) + recent likes (20%)
            (cs.fact_count * 0.4 + cs.recent_views * 0.4 + cs.recent_likes * 0.2) AS trending_score
        FROM category_stats cs
    )
    SELECT 
        cm.category_name,
        cm.topic_id,
        cm.icon_name,
        cm.is_premium,
        cm.is_featured,
        ts.fact_count,
        ts.recent_views,
        ts.recent_likes,
        ts.trending_score
    FROM category_metadata cm
    INNER JOIN trending_scores ts ON cm.category_name = ts.category
    ORDER BY ts.trending_score DESC, ts.fact_count DESC
    LIMIT limit_count;
END;
$$ LANGUAGE plpgsql;

-- Grant execute permission
GRANT EXECUTE ON FUNCTION get_trending_categories(INTEGER) TO anon, authenticated;

-- Test the function
-- SELECT * FROM get_trending_categories(10);
