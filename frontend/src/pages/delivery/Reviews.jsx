import React, { useState, useEffect } from 'react';
import api from '../../api/config';
import toast from 'react-hot-toast';

export default function DeliveryReviews() {
  const [reviews, setReviews] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchReviews = async () => {
      try {
        const res = await api.get('/delivery/reviews');
        setReviews(res.data);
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
        <h1 className="page-title">⭐ My Reviews</h1>
        <p className="page-subtitle">See your delivery ratings from customers</p>
      </div>

      {reviews.length === 0 ? (
        <div className="empty-state">
          <div className="empty-icon">📝</div>
          <h3>No Reviews Yet</h3>
          <p>Once you complete deliveries, customer reviews will appear here.</p>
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
              <div style={{ color: '#3b82f6', fontSize: '1.1rem', letterSpacing: 2 }}>
                {'⭐'.repeat(r.delivery_rating)}{'☆'.repeat(5 - r.delivery_rating)}
              </div>
              <p style={{ color: 'var(--text)', fontSize: '0.95rem', fontStyle: 'italic', background: 'rgba(255,255,255,0.02)', padding: 12, borderRadius: 8, borderLeft: '3px solid #3b82f6' }}>
                "{r.delivery_review}"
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
