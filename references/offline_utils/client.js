const dgram = require("dgram");
 
const client = dgram.createSocket("udp4");
 
client.send("hello,follow cat broadCast data!", 8081, "192.168.1.67", (err, bytes) => {
  console.error(err);
  console.log(bytes);
  client.close();
  client.on("close", () => {
    console.log("close");
  });
});