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
};
