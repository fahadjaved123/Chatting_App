const { User } = require('../models/User');


async function handelsignupUser(req, res) {
    const { username, email, password } = req.body;
    if (!req.body) {
        return res.Status(400).json({ 'Status': 'UnSuccessfull email name is required' })
    } else {
        const user = await User.create({
            username,
            email,
            password,
        });

        return res.json({ 'Status': "Successfull", 'user': user._id });
    }

}
async function handelUserSignin(req, res) {
    const { email, password } = req.body;
    try {
        const token = await User.matchpassword(email, password);
        return res.json({ "token": token });
    } catch (e) {
        return res.status(404).json({ "Error": `Incorrect email or password ${e}` });
    }
}
async function handelGetAllUsers(req, res) {

    try {
        const users = await User.find({});
        return res.json({ "users": users });
    } catch (e) {
        return res.json({ "Error": `Incorrect email or password ${e}` });
    }
}



module.exports = {
    handelsignupUser,
    handelUserSignin,
    handelGetAllUsers
}