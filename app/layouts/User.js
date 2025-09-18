import React, {PureComponent} from 'react';
import {
  Alert,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
  Modal,
  TouchableWithoutFeedback,
  FlatList,
  TouchableHighlight,
  TextInput,
} from 'react-native';
import Nav from '../components/Nav';
import ErrorHandle from '../components/base/ErrorHandle';
import * as LoginPleaseComponent from './LoginPlease';
import * as BindMobile from './BindMobile';
import LoginPleaseMixin from './LoginPleaseMixin';
import connectComponent from '../utils/connectComponent';
import {status} from '../../common/Defines';

const LoginPlease = connectComponent(LoginPleaseComponent);

class User extends PureComponent {
  constructor(props) {
    super(props);
    this.state = {
      modeDialogVisible: false,
      avatarSource: null,
      originalUrl: null,
      modalVisible: false,
      number: '',
      name: '',
      gender: '',
      age: '',
      region_id: '',
      credit: '',
      class_id: '',
      edate: '',
      stu_status: '',

      formFields: [
        {key: 'number', label: '学号', placeholder: '请输入学号', value: ''},
        {key: 'name', label: '姓名', placeholder: '请输入姓名', value: ''},
        {key: 'gender', label: '性别', placeholder: '请输入性别', value: ''},
        {key: 'age', label: '年龄', placeholder: '请输入年龄', value: ''},
        {
          key: 'region_id',
          label: '地区ID',
          placeholder: '请输入地区ID',
          value: '',
        },
        {key: 'credit', label: '学分', placeholder: '请输入学分', value: ''},
        {
          key: 'class_id',
          label: '班级ID',
          placeholder: '请输入班级ID',
          value: '',
        },
        {
          key: 'edate',
          label: '入学日期',
          placeholder: '请输入入学日期',
          value: '',
        },
        {
          key: 'stu_status',
          label: '学生状态',
          placeholder: '请输入学生状态',
          value: '',
        },
      ],
    };
    this.navs = {
      Center: {
        text: '个人中心',
      },
    };
  }

  componentDidMount() {
    this._getUserInfo();
  }

  _getUserInfo = () => {
    const {actions, user} = this.props;
    actions.updateClientUserInfo(user);
  };

  toUserSetting = () => this.props.navigation.navigate('UserSetting');

  toConnectDevice = () => this.props.navigation.navigate('ConnectDevice');

  insertStudent = () => {
    this.openModal();
    console.log('test');
  };

  showAlertDialog = () => {
    this.setState({
      modeDialogVisible: true,
    });
  };

  dismissAlertDialog = () => {
    this.setState({
      modeDialogVisible: false,
    });
  };

  closeModal = () => {
    this.setState({modalVisible: false});
  };

  openModal = () => {
    this.setState({modalVisible: true});
  };

  _insertStudentInfo = () => {
    const {actions} = this.props;

    actions.insertStudent({
      number: this.state.number,
      name: this.state.name,
      gender: this.state.gender,
      age: this.state.age,
      region_id: this.state.region_id,
      credit: this.state.credit,
      class_id: this.state.class_id,
      edate: this.state.edate,
      stu_status: this.state.stu_status,
    });
  };

  handleInputChange = (id, text) => {
    const updatedFormFields = this.state.formFields.map(field =>
      field.key === id ? {...field, value: text} : field,
    );
    this.setState({formFields: updatedFormFields});
  };

  renderFormField = ({item}) => {
    return (
      <View style={styles.inputContainer}>
        <Text style={styles.label}>{item.label}</Text>
        <TextInput
          style={[styles.input, item.multiline && styles.multilineInput]}
          placeholder={item.placeholder}
          value={item.value}
          onChangeText={text => this.handleInputChange(item.key, text)}
          autoCapitalize={item.autoCapitalize || 'sentences'}
          keyboardType={item.keyboardType || 'default'}
          secureTextEntry={item.secureTextEntry || false}
          multiline={item.multiline || false}
          numberOfLines={item.numberOfLines || 1}
        />
      </View>
    );
  };

  render() {
    const {navigation, userInfo} = this.props;

    this.navs.Right = {
      image: require('../images/user/gear.png'),
      onPress: () => navigation.navigate('Setting'),
    };

    // 如果用户信息获取失败
    if (!userInfo) {
      return (
        <View style={styles.container}>
          <ErrorHandle onPress={this._getUserInfo} />
        </View>
      );
    }

    return (
      <View style={styles.viewContainer}>
        <Nav navs={this.navs} />
        <TouchableWithoutFeedback>
          <Modal
            transparent={true}
            visible={this.state.modalVisible}
            onRequestClose={this.closeModal}
          >
            <View style={{width: 500, height: 500, backgroundColor: 'gray'}}>
              <View>
                <View onLayout={this._handleLayoutTitle} style={[styles.title]}>
                  <Text style={{alignItems: 'center'}}>{'增加学生'}</Text>
                </View>
                <FlatList
                  style={{padding: 10, backgroundColor: 'white'}}
                  data={this.state.formFields}
                  renderItem={this.renderFormField}
                  keyExtractor={item => item.key}
                />
                <TouchableHighlight
                  style={{
                    backgroundColor: '#2D343B',
                    alignItems: 'center',
                    padding: 10,
                  }}
                  onPress={() => {
                    const studentData = {};
                    this.state.formFields.forEach(field => {
                      studentData[field.key] = field.value;
                    });
                    const {actions} = this.props;
                    actions.insertStudent(studentData, data => {
                      if (data.status == status.success) {
                        Alert.alert('成功', '学生增加成功', [
                          {text: 'OK', onPress: () => this.closeModal()},
                        ]);
                      } else {
                        Alert.alert('失败', data.msg || '学生增加失败');
                      }
                    });
                  }}
                >
                  <Text style={{color: 'white'}}>提交</Text>
                </TouchableHighlight>
                <TouchableHighlight
                  onPress={this.closeModal}
                  style={{
                    backgroundColor: '#2D343B',
                    alignItems: 'center',
                    padding: 10,
                  }}
                >
                  <Text style={{color: 'white'}}>关闭</Text>
                </TouchableHighlight>
              </View>
            </View>
          </Modal>
        </TouchableWithoutFeedback>
        <View style={styles.bgWall}>
          <TouchableOpacity
            style={styles.userInfoContainer}
            onPress={this.toUserSetting}
          >
            <Text style={styles.userInfoNameText}>
              {userInfo.name || userInfo.phone}
            </Text>
          </TouchableOpacity>
        </View>
        <View style={styles.space} />
        <View style={styles.container}>
          <TouchableOpacity style={[styles.row]} onPress={this.toConnectDevice}>
            <View>
              <Text style={styles.rowText}>学生管理</Text>
            </View>
          </TouchableOpacity>
        </View>
        <View style={styles.container}>
          <TouchableOpacity style={[styles.row]} onPress={this.insertStudent}>
            <View>
              <Text style={styles.rowText}>增加学生</Text>
            </View>
          </TouchableOpacity>
        </View>
      </View>
    );
  }
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: 'white',
  },
  viewContainer: {
    flex: 1,
  },
  userInfoContainer: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    padding: 15,
    flex: 1,
  },
  userInfoNameText: {
    fontSize: 14,
    color: 'white',
  },
  orderItem: {
    alignItems: 'center',
  },
  bgWall: {
    backgroundColor: '#2D343B',
    paddingTop: 10,
    paddingBottom: 10,
    flexDirection: 'row',
    justifyContent: 'flex-start',
    alignItems: 'center',
  },
  iconWrapper: {
    flexDirection: 'row',
    justifyContent: 'space-around',
    alignItems: 'center',
  },
  iconTouchable: {
    justifyContent: 'center',
    alignItems: 'center',
    paddingLeft: 20,
    paddingRight: 20,
  },
  loading: {
    flex: 1,
    width: 50,
  },
  space: {
    height: 10,
    backgroundColor: '#f1f1f1',
  },
  loadingWrapper: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
  },
  rowContainer: {
    flexDirection: 'row',
    justifyContent: 'flex-start',
    alignItems: 'center',
  },
  row: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    borderBottomWidth: 1,
    borderBottomColor: 'rgba(0,0,0,0.1)',
    padding: 15,
  },
  rowText: {
    fontSize: 14,
  },
  title: {
    fontSize: 16,
    alignItems: 'center',
  },
  titleWrapper: {
    paddingLeft: 10,
    paddingTop: 10,
    paddingBottom: 10,
  },
});

export const LayoutComponent = LoginPleaseMixin(User, BindMobile, LoginPlease);
export function mapStateToProps(state, props) {
  return {
    user: state.user,
    userInfo: state.user.publicInfo,
  };
}
