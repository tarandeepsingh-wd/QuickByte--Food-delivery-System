import React, { useState, useEffect } from 'react';
import api from '../../api/config';
import toast from 'react-hot-toast';

export default function RestaurantReviews() {
  const [reviews, setReviews] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchReviews = async () => {
      try {
        const myRes = await api.get('/restaurant/my');
        if (myRes.data?.length > 0) {
          const restaurant_id = myRes.data[0].restaurant_id;
          const reviewsRes = await api.get(`/restaurant/${restaurant_id}/reviews`);
          setReviews(reviewsRes.data);
        }
      } catch (err) {
        toast.error('Failed to fetch reviews');
      } finally {
        setLoading(false);
      }
    };
    fetchReviews();
  }, []);

  if (loading) return <div className="spinner" />;

  return (
    <div>
      <div className="page-header">
        <h1 className="page-title">⭐ Customer Reviews</h1>
        <p className="page-subtitle">See what your customers are saying about your restaurant</p>
      </div>

      {reviews.length === 0 ? (
        <div className="empty-state">
          <div className="empty-icon">📝</div>
          <h3>No Reviews Yet</h3>
          <p>Once customers rate and review your orders, they will appear here.</p>
        </div>
      ) : (
        <div className="grid-2">
          {reviews.map((r, i) => (
            <div key={i} style={{ background: 'var(--surface)', border: '1px solid var(--border)', borderRadius: 'var(--radius)', padding: 24, display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <span style={{ fontWeight: 800, fontSize: '1.05rem' }}>{r.customer_name || 'Customer'}</span>
                <span style={{ color: 'var(--text-muted)', fontSize: '0.85rem' }}>
                  {new Date(r.created_at).toLocaleDateString()}
                </span>
              </div>
              <div style={{ color: '#f59e0b', fontSize: '1.1rem', letterSpacing: 2 }}>
                {'⭐'.repeat(r.restaurant_rating)}{'☆'.repeat(5 - r.restaurant_rating)}
              </div>
              <p style={{ color: 'var(--text)', fontSize: '0.95rem', fontStyle: 'italic', background: 'rgba(255,255,255,0.02)', padding: 12, borderRadius: 8, borderLeft: '3px solid #f59e0b' }}>
                "{r.restaurant_review}"
              </p>
              <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>
                Order #{r.order_id}
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
