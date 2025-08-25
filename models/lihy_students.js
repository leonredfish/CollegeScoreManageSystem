module.exports = function (sequelize, DataTypes) {
  return sequelize.define(
    'lihy_students',
    {
      lhy_student_number: {
        type: DataTypes.STRING(20),
        primaryKey: true,
        allowNull: false,
      },
      lhy_student_name: {
        type: DataTypes.STRING(50),
        allowNull: false,
      },
      lhy_student_gender: {
        type: DataTypes.ENUM('男', '女', '其他'),
        allowNull: true,
      },
      lhy_student_age: {
        type: DataTypes.INTEGER,
        validate: {
          min: 16,
          max: 60,
        },
      },
      lhy_region_id: {
        type: DataTypes.INTEGER,
        allowNull: true,
      },
      lhy_student_total_credits: {
        type: DataTypes.INTEGER,
        defaultValue: 0,
        validate: {
          min: 0,
        },
      },
      lhy_class_id: {
        type: DataTypes.INTEGER,
        allowNull: true,
      },
      lhy_enrollment_date: {
        type: DataTypes.DATEONLY,
        defaultValue: DataTypes.NOW,
      },
      lhy_student_status: {
        type: DataTypes.ENUM('在读', '毕业', '休学', '退学'),
        defaultValue: '在读',
      },
    },
    {
      tableName: 'lihy_students',
      timestamps: false,
      validate: {
        // 组合检查约束（如果需要）
        ageAndCreditsCheck() {
          if (this.lhy_student_age < 16 || this.lhy_student_age > 60) {
            throw new Error('年龄必须在16-60岁之间');
          }
          if (this.lhy_student_total_credits < 0) {
            throw new Error('学分不能为负数');
          }
        },
      },
    },
  );
};
