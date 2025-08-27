import React, {PureComponent} from 'react';
import {
  View,
  Platform,
  TouchableOpacity,
  Text,
  TextInput,
  Dimensions,
  StyleSheet,
  FlatList,
} from 'react-native';
import Nav from '../components/Nav';
import * as utils from '../utils';

const {width} = Dimensions.get('window');

class ConnectDevice extends PureComponent {
  constructor(props) {
    super(props);
    this.state = {
      ssid: '',
    };
    this.password = '';
    this.id2 = 'Y00F340077ECC5507';
    this.sign = 'W9zdjDuBpv9Dx0VKpL7/0uT0B7fL/MUW';
    this.navs = {
      Left: {
        image: require('../images/common/drawer.png'),
        onPress: props.navigation.toggleDrawer,
      },
      Center: {
        text: '人员管理',
      },
    };
    if (Platform.OS !== 'web') {
      this.navs.Right = {
        image: require('../images/common/icon_saoyisao.png'),
        onPress: () =>
          props.navigation.navigate('QRCodes', {isConnectDevice: true}),
      };
    }
  }

  componentDidMount() {
    this.getSsid();
  }

  getSsid = () => {};

  onSsidChangeText = text => {
    this.setState({
      ssid: utils.trim(text),
    });
  };

  onPwdChangeText = text => {
    this.password = text;
  };

  _renderSsid() {
    return (
      <View style={styles.inputWrapper}>
        <View style={styles.inputRow}>
          <Text style={styles.inputHint}>输入 ssid:</Text>
          <TextInput
            ref={view => {
              this.textInput = view;
            }}
            style={styles.inputInput}
            placeholder={'在此输入ssid'}
            defaultValue={this.state.ssid}
            onChangeText={this.onSsidChangeText}
          />
        </View>
        <View style={styles.inputRow}>
          <Text style={styles.inputHint}>输入 passwd:</Text>
          <TextInput
            ref={view => {
              this.textInput = view;
            }}
            secureTextEntry={true}
            style={styles.inputInput}
            placeholder={'在此输入密码'}
            defaultValue={this.password}
            onChangeText={this.onPwdChangeText}
          />
        </View>
      </View>
    );
  }

  _renderId2() {
    return (
      <View style={styles.inputWrapper}>
        <View style={styles.row}>
          <TouchableOpacity
            style={styles.registerButton}
            onPress={this._getStudentInfo.bind(this)}
          >
            <Text style={styles.buttonText}>学生信息</Text>
          </TouchableOpacity>
        </View>
      </View>
    );
  }

  _onWifiBroadcast() {
    const {actions} = this.props;

    actions.registerDev(this.id2, this.sign, '', () => {
      actions.updateDevices();
      actions.toast('注册成功');
    });
  }

  _getStudentInfo() {
    const {actions} = this.props;

    actions.getStudents({});
  }

  distribution() {}

  registerDev(id2, sign) {
    const {actions} = this.props;
    if (id2) {
      actions.toast('连接设备成功');
      actions.registerDev(id2, sign, '', () => {
        actions.updateDevices();
        actions.toast('注册成功');
      });
    } else {
      actions.toast('连接设备失败，请重试');
    }
  }

  renderStudent = ({item}) => {
    return (
      <Text key={item.lhy_student_number} style={styles.subTitle}>
        {item.lhy_student_number} {item.lhy_student_name} {item.lhy_region_id}
      </Text>
    );
  };

  render() {
    const {navigation, students} = this.props;

    return (
      <View style={styles.container}>
        <Nav navs={this.navs} />

        {Platform.OS === 'web' && this._renderId2()}
        <View style={{flex: 1}}>
          <FlatList
            style={styles.subTitle}
            data={students}
            renderItem={this.renderStudent}
          />
        </View>
      </View>
    );
  }
}

const styles = StyleSheet.create({
  container: {
    backgroundColor: '#2D343B',
    flex: 1,
  },
  row: {
    flexDirection: 'row',
  },
  registerButton: {
    flex: 1,
  },
  buttonText: {
    fontSize: 17,
    color: '#FFFFFF',
    textAlign: 'center',
    margin: 10,
    padding: 5,
    backgroundColor: '#16AFAD',
  },
  inputWrapper: {
    backgroundColor: 'white',
    alignItems: 'flex-end',
    justifyContent: 'space-around',
  },
  inputRow: {
    flexDirection: 'row',
    justifyContent: 'flex-end',
    alignItems: 'center',
  },
  inputHint: {
    paddingRight: 10,
  },
  inputInput: {
    width: width - 100,
  },
});

export const LayoutComponent = ConnectDevice;
export function mapStateToProps(state) {
  return {
    devices: state.device.ndata,
    students: state.device.students,
  };
}
