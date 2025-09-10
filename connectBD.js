const mongo = require('mongoose');

function COnnectionDB(url){
    return mongo.connect(url);
}
module.exports=COnnectionDB;