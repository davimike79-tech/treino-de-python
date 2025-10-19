const http = require('http')

const server = http.createServer((req, res) => {
  if (req.url.startsWith('/api') || req.url === '/') {
    const fs = require('fs')
    const data = fs.readFileSync(require('path').join(__dirname, '..', '.data', 'shared.json'))
    res.writeHead(200, {'Content-Type': 'application/json; charset=utf-8'})
    res.end(data)
  } else {
    res.writeHead(404)
    res.end()
  }
})

server.listen(4000, '127.0.0.1', () => console.log('Node API running on http://127.0.0.1:4000'))
