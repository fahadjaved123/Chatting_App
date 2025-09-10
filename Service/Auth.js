const Jwt = require('jsonwebtoken');
const secert = "User@123"
function setUser(user) {
    const payload = {
        _id: user._id,
        name: user.username,
        email: user.email,
        profileImageUrl: user.profileImageUrl,
    }
    const token = Jwt.sign(payload, secert);
    return token;
}
function getUser(token) {
    if (!token) return null;
    try {
        const payload=Jwt.verify(token, secert);
        return payload;
    } catch (e) {
        return null;
    }
}
module.exports = {
    setUser,
    getUser,
}