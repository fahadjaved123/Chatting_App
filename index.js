const express = require('express');
const http = require('http');
const { Server } = require("socket.io");
const PORT = process.env.PORT || 8000;
const connectionDB = require('./connectBD');
const path = require('path');
const userrouter = require('./Routes/user')
const app = express();
const { Msg } = require('./models/Msg');
const { Socket } = require('dgram');

app.use(express.urlencoded({ extended: true }));
app.use(express.json({}));
app.use(express.static(path.resolve("./Public")));

const server = http.createServer(app)
connectionDB('mongodb://127.0.0.1:27017/Chat').then(() => {
    console.log('Mongo DB is connected');
}).catch((e) => {
    console.log(`Error in Connection to DB ${e}`);
});
const io = new Server(server);
const users = {};
const Session = {};
let onlineUsers = {};

// for connection to any I/O device to the server Socket.Io we get the scoket

io.on('connection', async (Socket) => {

    const userid = Socket.handshake.headers['id'];
    let sessionId = Socket.handshake.auth.sessionid;
    console.log(`sessionId ${sessionId}`)
    // userid
    if (!userid) {
        console.log("❌ No userId provided, disconnecting...");
        return socket.disconnect();

    }
    if (!sessionId) {
        sessionId = Math.random().toString(36);
        Session[sessionId] = { userid, SocketId: Socket.id, createdAt: Date.now(), };
        console.log("New Session", sessionId, "for user", userid);
    } else {
        if (Session[sessionId]) {
            Session[sessionId].SocketId = Socket.id,
                console.log("♻️ Existing Session reconnected:", sessionId);
        }
        else {

        }
    }
    users[userid] = { socketid: Socket.id, status: "online" };
    onlineUsers[userid] = { socketid: Socket.id, status: "online" };
    console.log(onlineUsers);
    console.log(`${userid} connect to the ${Socket.id}`);
    console.log('new user is connected', Socket.id);
    console.log('session id', sessionId);
    // socket id emit
    Socket.emit('sessionid', sessionId);
    io.emit("Status", { userid, status: "online" });
    io.emit("onlineUsers", (onlineUsers));
    //
    Socket.on("user-typing", (data) => {
        console.log(data);
        io.emit('typing', {
            userid: data.userid
        });

    });


    const unseenmsg = await Msg.find({})
    if (unseenmsg.length > 0) {
        const formatted = unseenmsg.map(m => ({
            senderid: m.senderid,
            text: m.Msg,   // yahan Msg -> text bana diya
        }));
        Socket.emit("unseen-msg", formatted);

        await Msg.updateMany(
            { receiverId: userid, seen: false },
            { $set: { seen: true } }
        );
        console.log(`📤 Delivered ${unseenmsg.length} unseen msgs to ${userid}`);
    }

    Socket.on('disconnect', () => {
        if (userid) {
            delete onlineUsers[userid];
            io.emit("onlineUsers", (onlineUsers));
            users[userid].status = "offline";
            console.log(`${userid} is offline`);
            io.emit("Status", { userid, status: "offline" });
        }
    })

    // listen on clients msg and then forword to the reciver client
    Socket.on('msg', async (msg) => {
        io.emit("Status", { userid: msg.senderid, status: "online" });
        console.log(msg);
        const receiverSocketId = users[msg.receiverId];
        const reciver = users[msg.receiverId];
        console.log(receiverSocketId);

        // Store the msg in Db 
        const msgt = await Msg.create({
            senderid: msg.senderid,
            receiverId: msg.receiverId,
            Msg: msg.text,
            seen: (reciver && reciver.status === "online" && io.sockets.sockets.get(reciver.socketid)) ? true : false,
        });

        // emit the status of user 
        io.emit("Status", { userid, status: "online" });
        if (reciver && reciver.status === "online" && io.sockets.sockets.get(reciver.socketid)) {
            io.to(reciver.socketid).emit("msg", {
                senderid: msgt.senderid,
                text: msgt.Msg,
                createdAt: msgt.createdAt,
            });
            console.log(` Message delivered live to ${msg.receiverId}`);
        } else {
            console.log(` Stored unseen msg for ${msg.receiverId}`);
        }
    })
}

)


app.get('/', (req, res) => {
    return res.send("Hello from server ");
})
app.use('/user', userrouter);
server.listen(PORT, () => {
    console.log(`Server is started at port ${PORT}`);
})