module.exports = function (sequelize, DataTypes) {
  return sequelize.define(
    'LihyRegions',
    {
      lhy_region_id: {
        type: DataTypes.INTEGER,
        autoIncrement: true,
        primaryKey: true,
      },
      lhy_region_name: {
        type: DataTypes.STRING(50),
        allowNull: false,
        unique: true,
      },
    },
    {
      tableName: 'lihy_Regions',
      timestamps: false, // Disable createdAt and updatedAt fields
    },
  );
};
