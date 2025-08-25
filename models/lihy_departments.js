module.exports = function (sequelize, DataTypes) {
  return sequelize.define(
    'lihy_Departments',
    {
      lhy_department_id: {
        type: DataTypes.INTEGER,
        autoIncrement: true,
        primaryKey: true,
      },
      lhy_department_name: {
        type: DataTypes.STRING(50),
        allowNull: false,
        unique: true,
      },
    },
    {
      tableName: 'lihy_Departments',
      timestamps: false, // Disable createdAt and updatedAt fields
    },
  );
};
