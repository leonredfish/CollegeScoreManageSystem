module.exports = function (sequelize, DataTypes) {
  return sequelize.define(
    'lihy_classes',
    {
      lhy_class_id: {
        type: DataTypes.INTEGER,
        autoIncrement: true,
        primaryKey: true,
      },
      lhy_class_name: {
        type: DataTypes.STRING(50),
        allowNull: false,
      },
      lhy_department_id: {
        type: DataTypes.INTEGER,
        references: {
          model: 'lihy_departments',
          key: 'lhy_department_id',
        },
        onDelete: 'CASCADE',
      },
    },
    {
      tableName: 'lihy_classes',
      timestamps: false,
      uniqueKeys: {
        unique_class_department: {
          fields: ['lhy_class_name', 'lhy_department_id'],
        },
      },
    },
  );
};
