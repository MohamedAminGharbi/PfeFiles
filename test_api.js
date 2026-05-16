const http = require('http');
async function doReq(path, body, token) {
  return new Promise((resolve) => {
    const req = http.request({
      hostname: 'localhost',
      port: 3000,
      path: path,
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ' + token
      }
    }, res => {
      let data = '';
      res.on('data', c => data += c);
      res.on('end', () => resolve({ status: res.statusCode, data: JSON.parse(data) }));
    });
    req.write(JSON.stringify(body));
    req.end();
  });
}

async function run() {
  const login = await doReq('/api/auth/login', { cin_or_email: 'admin@iset.tn', password: 'password123' }, '');
  const token = login.data.token;
  
  if (!token) {
    console.error('Login failed! No token returned.', login);
    return;
  }
  
  console.log('--- ANNOUNCEMENTS ---');
  console.log(await doReq('/api/admin/announcements', { title: 'Test Ann', body: 'Test body', author: 'Admin', priority: 'info', category: 'evenement', attachments: [] }, token));

  console.log('--- JOBS ---');
  console.log(await doReq('/api/admin/job-offers', { title: 'Test Job', company: 'Test Co', type: 'stage' }, token));

  console.log('--- EXAMS ---');
  console.log(await doReq('/api/admin/exams', { subject: 'Maths', code: 'M1', exam_date: '2026-05-01', exam_time: '10:00:00' }, token));

  console.log('--- DELIBERATION ---');
  console.log(await doReq('/api/admin/deliberation', { student_id: 11, subject: 'Math', code: 'M1', semester: 'S1' }, token));
}
run();
