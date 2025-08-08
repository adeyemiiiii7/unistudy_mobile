const { Course } = require('../models');

const courses = [
  // School of Computing and Digital Technology
  { id: 'CMP6213', name: 'Mobile and Wearable Application Development', courseCode: 'CMP6213', department: 'School of Computing and Digital Technology', level: 6 },
  { id: 'CMP6214', name: 'User Experience Design', courseCode: 'CMP6214', department: 'School of Computing and Digital Technology', level: 6 },
  { id: 'CMP6215', name: 'Advanced Web Development', courseCode: 'CMP6215', department: 'School of Computing and Digital Technology', level: 6 },
  { id: 'CMP6216', name: 'Artificial Intelligence Applications', courseCode: 'CMP6216', department: 'School of Computing and Digital Technology', level: 6 },
  { id: 'CMP6217', name: 'Cybersecurity Strategies', courseCode: 'CMP6217', department: 'School of Computing and Digital Technology', level: 6 },

  // School of Engineering
  { id: 'ENG6210', name: 'Advanced Control Systems', courseCode: 'ENG6210', department: 'School of Engineering', level: 6 },
  { id: 'ENG6211', name: 'Sustainable Energy Solutions', courseCode: 'ENG6211', department: 'School of Engineering', level: 6 },
  { id: 'ENG6212', name: 'Robotics and Automation', courseCode: 'ENG6212', department: 'School of Engineering', level: 6 },
  { id: 'ENG6213', name: 'Structural Analysis and Design', courseCode: 'ENG6213', department: 'School of Engineering', level: 6 },
  { id: 'ENG6214', name: 'Transportation Engineering', courseCode: 'ENG6214', department: 'School of Engineering', level: 6 },

  // School of Built Environment
  { id: 'BEN6210', name: 'Urban Planning Strategies', courseCode: 'BEN6210', department: 'School of Built Environment', level: 6 },
  { id: 'BEN6211', name: 'Sustainable Construction Methods', courseCode: 'BEN6211', department: 'School of Built Environment', level: 6 },
  { id: 'BEN6212', name: 'Building Information Modeling (BIM) Applications', courseCode: 'BEN6212', department: 'School of Built Environment', level: 6 },
  { id: 'BEN6213', name: 'Environmental Impact Assessment', courseCode: 'BEN6213', department: 'School of Built Environment', level: 6 },
  { id: 'BEN6214', name: 'Real Estate Development', courseCode: 'BEN6214', department: 'School of Built Environment', level: 6 },

  // Birmingham City Business School
  { id: 'BUS6210', name: 'Strategic Management', courseCode: 'BUS6210', department: 'Birmingham City Business School', level: 6 },
  { id: 'BUS6211', name: 'International Marketing', courseCode: 'BUS6211', department: 'Birmingham City Business School', level: 6 },
  { id: 'BUS6212', name: 'Financial Risk Analysis', courseCode: 'BUS6212', department: 'Birmingham City Business School', level: 6 },
  { id: 'BUS6213', name: 'Entrepreneurship and Innovation', courseCode: 'BUS6213', department: 'Birmingham City Business School', level: 6 },
  { id: 'BUS6214', name: 'Corporate Social Responsibility', courseCode: 'BUS6214', department: 'Birmingham City Business School', level: 6 },

  // School of Law
  { id: 'LAW6210', name: 'International Trade Law', courseCode: 'LAW6210', department: 'School of Law', level: 6 },
  { id: 'LAW6211', name: 'Intellectual Property Rights', courseCode: 'LAW6211', department: 'School of Law', level: 6 },
  { id: 'LAW6212', name: 'Criminal Evidence', courseCode: 'LAW6212', department: 'School of Law', level: 6 },
  { id: 'LAW6213', name: 'Human Rights Law', courseCode: 'LAW6213', department: 'School of Law', level: 6 },
  { id: 'LAW6214', name: 'Employment Law', courseCode: 'LAW6214', department: 'School of Law', level: 6 },

  // School of Social Sciences
  { id: 'SOC6210', name: 'Contemporary Sociological Theories', courseCode: 'SOC6210', department: 'School of Social Sciences', level: 6 },
  { id: 'SOC6211', name: 'Globalization and Society', courseCode: 'SOC6211', department: 'School of Social Sciences', level: 6 },
  { id: 'SOC6212', name: 'Criminology and Justice', courseCode: 'SOC6212', department: 'School of Social Sciences', level: 6 },
  { id: 'SOC6213', name: 'Media and Society', courseCode: 'SOC6213', department: 'School of Social Sciences', level: 6 },
  { id: 'SOC6214', name: 'Social Research Methods', courseCode: 'SOC6214', department: 'School of Social Sciences', level: 6 },

  // School of Nursing and Midwifery
  { id: 'NUR6210', name: 'Leadership in Healthcare', courseCode: 'NUR6210', department: 'School of Nursing and Midwifery', level: 6 },
  { id: 'NUR6211', name: 'Advanced Clinical Practice', courseCode: 'NUR6211', department: 'School of Nursing and Midwifery', level: 6 },
  { id: 'NUR6212', name: 'Public Health Nursing', courseCode: 'NUR6212', department: 'School of Nursing and Midwifery', level: 6 },
  { id: 'NUR6213', name: 'Mental Health Nursing', courseCode: 'NUR6213', department: 'School of Nursing and Midwifery', level: 6 },
  { id: 'NUR6214', name: 'Pediatric Nursing', courseCode: 'NUR6214', department: 'School of Nursing and Midwifery', level: 6 },

  // School of Education and Social Work
  { id: 'EDU6210', name: 'Curriculum Innovation', courseCode: 'EDU6210', department: 'School of Education and Social Work', level: 6 },
  { id: 'EDU6211', name: 'Inclusive Education Practices', courseCode: 'EDU6211', department: 'School of Education and Social Work', level: 6 },
  { id: 'EDU6212', name: 'Educational Leadership and Management', courseCode: 'EDU6212', department: 'School of Education and Social Work', level: 6 },
  { id: 'EDU6213', name: 'Special Educational Needs', courseCode: 'EDU6213', department: 'School of Education and Social Work', level: 6 },
  { id: 'EDU6214', name: 'Assessment and Evaluation in Education', courseCode: 'EDU6214', department: 'School of Education and Social Work', level: 6 }
];

const seedCourses = async () => {
  try {
    // Check if courses already exist
    const existingCourses = await Course.count();
    
    if (existingCourses === 0) {
      // Insert new courses
      await Course.bulkCreate(courses);
      console.log('Courses seeded successfully');
    } else {
      console.log('Courses already exist, skipping seeding');
    }
  } catch (error) {
    console.error('Error seeding courses:', error);
  }
};

module.exports = seedCourses; 