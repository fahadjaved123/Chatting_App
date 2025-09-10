const mongo = require('mongoose');
const { randomBytes, createHmac } = require('crypto')
const {setUser}=require('../Service/Auth');
const userSchema = mongo.Schema({
    username: {
        type: String,
        required: true,
    },
    email: {
        type: String,
        required: true,
        unique: true,
    },
    password: {
        type: String,
        required: true,
    },
    profileImageUrl: {
        type: String,
        default: "/Images/default.jpg"
    },
    salt: {
        type: String,
    }
}, { timestamps: true });

userSchema.pre('save', async function (next) {
    const user = this;
    if (!user.isModified('password')) return;
    const salt = randomBytes(32).toString('hex');
    const hashedpassword = await createHmac('sha256', salt).update(user.password).digest('hex');
    user.password = hashedpassword;
    user.salt = salt;
    next();
});
userSchema.static('matchpassword', async function (email, password) {
    const user = await this.findOne({ email });
    if (!user)
        throw new Error("User is not found Please check Your email");
    const salt = user.salt;
    const userpasword = user.password;
    const hashedpassword = await createHmac('sha256', salt).update(password).digest('hex');
    if (userpasword !== hashedpassword) throw new Error('Incorrect Password');
    const token= setUser(user);
    return token;
});
const User = mongo.model("users", userSchema);

module.exports = {
    User
}