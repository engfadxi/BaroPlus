const u = { full_name: "", email: "test@example.com", role: "student", is_active: true, is_verified: false };
const nameParts = u.full_name ? u.full_name.split(' ') : [];
const mapped = nameParts.map((p) => p[0]);
console.log("nameParts:", nameParts);
console.log("mapped:", mapped);
const initials = mapped.slice(0, 2).join('').toUpperCase() || (u.email ? u.email[0].toUpperCase() : '?');
console.log("initials:", initials);
