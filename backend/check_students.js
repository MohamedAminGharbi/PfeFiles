const db = require('./config/db');

db.query('SELECT id, cin_or_email, full_name, email, telephone, niveau, department, specialite, classe, role FROM users WHERE role = "student"')
  .then(([rows]) => {
    console.log('--- Student Accounts ---');
    rows.forEach(r => {
      console.log('');
      console.log('Name      :', r.full_name);
      console.log('CIN/Login :', r.cin_or_email);
      console.log('Password  : same as CIN →', r.cin_or_email);
      console.log('Email     :', r.email);
      console.log('Phone     :', r.telephone);
      console.log('Level     :', r.niveau);
      console.log('Dept      :', r.department);
      console.log('Specialite:', r.specialite);
      console.log('Classe    :', r.classe);
    });
    process.exit(0);
  })
  .catch(e => { console.error(e.message); process.exit(1); });
