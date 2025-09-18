var api = require('../../common/api.js');
var db = require('../../models/index.js');
var defines = require('../../common/Defines.js');
var aliyun_mts = require('../../instances/config.js').aliyun_mts;
var lihy_students = db.models.lihy_students;

module.exports = (router) => {
  router.get(api.apiPath + api.commonCfgGET.path, function* () {
    this.body = {
      oss: {
        Bucket: aliyun_mts.input.bucket,
        location: aliyun_mts.input.location,
        mtsOutputBucket: aliyun_mts.output.bucket,
        mtsOutputlocation: aliyun_mts.output.location,
      },
      videoLimit: {
        time: 180, //s
      },
    };
  });

  router.get(api.apiPath + api.devConfGeneralOptionsGET.path, function* () {
    var mode = [];
    mode.push(defines.mode[3]);
    this.body = {
      mode,
    };

    this.status = 200;
  });
  router.get(api.apiPath + api.studentListGET.path, getStudentsList);

  function* getStudentsList() {
    this.checkQuery('perpage').notEmpty().isInt().toInt();
    this.checkQuery('page').notEmpty().isInt().toInt();
    if (this.errors) {
      this.errors[0].errCode = 'deviceListGET_0';
      this.body = this.errors;
      this.status = 400;
      return;
    }
    var perpage = 10;
    var page = 1;
    var sort = ['id', 'DESC'];
    var uid = this.params.userDbid;

    if (this.query.sort) {
      sort = this.query.sort;
    }
    if (this.query.perpage) {
      perpage = this.query.perpage;
    }
    if (this.query.page) {
      page = this.query.page;
    }

    var students = yield lihy_students.findAll({});
    // console.log('students', students);

    this.body = {
      students,
    };
  }
  router.post(api.apiPath + api.studentInsert.path, insertStudent);
  function* insertStudent() {
    // const testData = {
    //   lhy_student_number: 'S2023021',
    //   lhy_student_name: '孙立人',
    //   lhy_student_gender: '男',
    //   lhy_student_age: 20,
    //   lhy_region_id: 1,
    //   lhy_student_total_credits: 8,
    //   lhy_class_id: 1,
    //   lhy_enrollment_date: '2023-09-01',
    //   lhy_student_status: '在读',
    // };
    const body = this.request.body;
    console.log('请求体 body:', body);

    console.log('测试数据:', JSON.stringify(body, null, 2));

    try {
      // 1. 首先尝试构建实例但不保存
      const studentInstance = lihy_students.build({
        lhy_student_number: body.number,
        lhy_student_name: body.name,
        lhy_student_gender: body.gender,
        lhy_student_age: parseInt(body.age),
        lhy_region_id: body.region_id ? parseInt(body.region_id) : null,
        lhy_student_total_credits: body.credit ? parseInt(body.credit) : 0,
        lhy_class_id: body.class_id ? parseInt(body.class_id) : null,
        lhy_enrollment_date: body.edate ? body.edate : new Date(),
        lhy_student_status: body.stu_status ? body.stu_status : '在读',
      });
      console.log('构建的实例:', studentInstance.toJSON());

      // 2. 验证实例
      yield studentInstance.validate();
      console.log('实例验证成功');

      // 3. 保存实例
      const newStudent = yield studentInstance.save();
      console.log('保存成功:', newStudent.toJSON());

      this.body = {success: true, data: newStudent};
      this.status = 200;
    } catch (err) {
      console.error('错误详情:', err);

      // 检查是否是验证错误
      if (err.name === 'SequelizeValidationError') {
        const errorDetails = err.errors.map(e => ({
          field: e.path,
          value: e.value,
          message: e.message,
        }));

        console.error('验证错误详情:', errorDetails);
        this.status = 400;
        this.body = {error: '数据验证失败', details: errorDetails};
      } else {
        this.status = 500;
        this.body = {error: '插入失败', message: err.message};
      }
    }

    console.log('=== 结束处理插入请求 ===');
    return;
  }
};
