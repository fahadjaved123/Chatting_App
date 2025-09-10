const mongoose = require('mongoose');

const MessageSchema = mongoose.Schema({
    Msg: {
        type: String,
        
    },
    senderid: {
        type: String,
    },
    receiverId: {
        type: String,
    },
    seen: {
        type: Boolean,
        default: false,
    },
}, { timestamps: true });

const Msg = mongoose.model("message", MessageSchema);

module.exports = {
    Msg
}