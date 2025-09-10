const express = require('express');
const router = express.Router();
const { handelUserSignin,handelsignupUser,handelGetAllUsers } = require('../controllers/user')

router.post('/login', handelUserSignin);
router.post('/sigup',handelsignupUser);
router.get('/',handelGetAllUsers);

module.exports = router;
