import '../../models/guide.dart';
import '../../models/pet.dart';
import '../../models/pet_photo.dart';
import '../../models/pet_record.dart';
import '../../models/pet_reminder.dart';
import '../../models/user_profile.dart';
import '../../models/weight_unit.dart';

final mockUser = UserProfile(
  id: 'user-demo',
  displayName: 'Leon',
  email: 'demo@allpets.local',
  weightUnitPreference: WeightUnitPreference.byPet,
);

final mockPets = <Pet>[
  Pet(
    id: 'pet-cat',
    userId: mockUser.id,
    name: '糯米',
    species: PetSpecies.cat,
    managementUnit: PetManagementUnit.individual,
    breed: '英短蓝猫',
    gender: PetGender.female,
    birthDate: DateTime(2022, 3, 12),
    arrivalDate: DateTime(2022, 6, 1),
    currentMetric: '4.8 kg',
    weightValue: 4.8,
    weightUnit: WeightUnit.kg,
    avatarColorValue: 0xFFF2C98B,
    notes: '喜欢晒太阳，换季时需要多梳毛。',
    speciesDetails: const {
      '生活环境': '室内',
      '毛发长度': '短毛',
      '饮食方式': '干粮 + 湿粮',
      '猫砂类型': '豆腐猫砂',
    },
  ),
  Pet(
    id: 'pet-dog',
    userId: mockUser.id,
    name: '可乐',
    species: PetSpecies.dog,
    managementUnit: PetManagementUnit.individual,
    breed: '柴犬',
    gender: PetGender.male,
    birthDate: DateTime(2021, 10, 18),
    arrivalDate: DateTime(2022, 1, 8),
    currentMetric: '11.6 kg',
    weightValue: 11.6,
    weightUnit: WeightUnit.kg,
    avatarColorValue: 0xFFE9A66F,
    notes: '精力充沛，傍晚散步时间最长。',
    speciesDetails: const {
      '体型': '中型',
      '活动水平': '高',
      '被毛类型': '双层毛',
      '生活环境': '室内',
    },
  ),
  Pet(
    id: 'pet-bird',
    userId: mockUser.id,
    name: '啾啾',
    species: PetSpecies.bird,
    managementUnit: PetManagementUnit.enclosure,
    breed: '玄凤鹦鹉',
    gender: PetGender.unknown,
    birthDate: DateTime(2023, 5, 20),
    arrivalDate: DateTime(2023, 8, 16),
    currentMetric: '92 g',
    weightValue: 92,
    weightUnit: WeightUnit.g,
    avatarColorValue: 0xFFF4D98B,
    notes: '上午最活跃，喜欢轻柔口哨声。',
    speciesDetails: const {
      '飞行状态': '正常飞行',
      '居住方式': '笼养 + 每日放飞',
      '饮食类型': '滋养丸 + 蔬果',
      '饲养方式': '单只',
    },
  ),
  Pet(
    id: 'pet-aquarium',
    userId: mockUser.id,
    name: '蓝湾',
    species: PetSpecies.aquatic,
    managementUnit: PetManagementUnit.aquarium,
    breed: '淡水热带鱼缸',
    gender: PetGender.notApplicable,
    arrivalDate: DateTime(2024, 4, 6),
    currentMetric: '60 L · 25.4℃',
    avatarColorValue: 0xFF9CCED8,
    notes: '群体缸，以灯科鱼和米虾为主。',
    speciesDetails: const {
      '水体类型': '淡水',
      '缸体体积': '60 L',
      '目标温度': '25℃',
      '过滤方式': '外置过滤',
    },
  ),
  Pet(
    id: 'pet-reptile',
    userId: mockUser.id,
    name: '阿绿',
    species: PetSpecies.reptile,
    managementUnit: PetManagementUnit.enclosure,
    breed: '豹纹守宫',
    gender: PetGender.female,
    birthDate: DateTime(2023, 9, 2),
    arrivalDate: DateTime(2023, 12, 10),
    currentMetric: '61 g · 热端 31℃',
    weightValue: 61,
    weightUnit: WeightUnit.g,
    avatarColorValue: 0xFFB8D5A3,
    notes: '傍晚活动，近期蜕皮状态稳定。',
    speciesDetails: const {
      '类群': '壁虎',
      '饲养箱': 'PVC 饲养箱',
      '目标湿度': '35%–45%',
      '饮食类型': '昆虫',
    },
  ),
  Pet(
    id: 'pet-small',
    userId: mockUser.id,
    name: '豆包',
    species: PetSpecies.rodent,
    managementUnit: PetManagementUnit.enclosure,
    breed: '金丝熊',
    gender: PetGender.male,
    birthDate: DateTime(2025, 11, 9),
    arrivalDate: DateTime(2026, 1, 2),
    currentMetric: '142 g',
    weightValue: 142,
    weightUnit: WeightUnit.g,
    avatarColorValue: 0xFFDDBA90,
    notes: '独居，喜欢纸棉垫材和夜间跑轮。',
    speciesDetails: const {
      '鼠类类群': '仓鼠',
      '居住方式': '笼舍',
      '饲养方式': '单只',
      '垫材类型': '纸棉',
    },
  ),
];

final mockRecords = <PetRecord>[
  PetRecord(
    id: 'record-cat-1',
    petId: 'pet-cat',
    type: PetRecordType.feeding,
    title: '早餐吃完啦',
    content: '湿粮 65g，食欲很好。',
    occurredAt: DateTime(2026, 7, 25, 8, 10),
  ),
  PetRecord(
    id: 'record-cat-2',
    petId: 'pet-cat',
    type: PetRecordType.weight,
    title: '本周体重',
    valueLabel: '4.8 kg',
    occurredAt: DateTime(2026, 7, 24, 20, 15),
  ),
  PetRecord(
    id: 'record-cat-3',
    petId: 'pet-cat',
    type: PetRecordType.elimination,
    title: '排便正常',
    content: '状态正常，无异常。',
    occurredAt: DateTime(2026, 7, 24, 9, 5),
  ),
  PetRecord(
    id: 'record-dog-1',
    petId: 'pet-dog',
    type: PetRecordType.walk,
    title: '清晨散步',
    content: '公园慢走 35 分钟。',
    valueLabel: '2.4 km',
    occurredAt: DateTime(2026, 7, 25, 7, 20),
  ),
  PetRecord(
    id: 'record-dog-2',
    petId: 'pet-dog',
    type: PetRecordType.feeding,
    title: '早餐',
    content: '主粮 120g，饮水正常。',
    occurredAt: DateTime(2026, 7, 25, 8, 15),
  ),
  PetRecord(
    id: 'record-dog-3',
    petId: 'pet-dog',
    type: PetRecordType.weight,
    title: '月度称重',
    valueLabel: '11.6 kg',
    occurredAt: DateTime(2026, 7, 22, 19, 30),
  ),
  PetRecord(
    id: 'record-bird-1',
    petId: 'pet-bird',
    type: PetRecordType.feeding,
    title: '更换早餐',
    content: '滋养丸和少量西兰花。',
    occurredAt: DateTime(2026, 7, 25, 8, 5),
  ),
  PetRecord(
    id: 'record-bird-2',
    petId: 'pet-bird',
    type: PetRecordType.molt,
    title: '换羽观察',
    content: '发现两根完整尾羽，精神正常。',
    occurredAt: DateTime(2026, 7, 24, 18, 40),
  ),
  PetRecord(
    id: 'record-bird-3',
    petId: 'pet-bird',
    type: PetRecordType.weight,
    title: '晨间体重',
    valueLabel: '92 g',
    occurredAt: DateTime(2026, 7, 23, 8, 0),
  ),
  PetRecord(
    id: 'record-aquarium-1',
    petId: 'pet-aquarium',
    type: PetRecordType.waterQuality,
    title: '水质测试',
    content: 'pH 7.0，氨和亚硝酸盐均为 0。',
    valueLabel: 'NO₃ 15 mg/L',
    occurredAt: DateTime(2026, 7, 25, 9, 15),
  ),
  PetRecord(
    id: 'record-aquarium-2',
    petId: 'pet-aquarium',
    type: PetRecordType.waterTemperature,
    title: '晨间水温',
    valueLabel: '25.4℃',
    occurredAt: DateTime(2026, 7, 25, 7, 45),
  ),
  PetRecord(
    id: 'record-aquarium-3',
    petId: 'pet-aquarium',
    type: PetRecordType.waterChange,
    title: '完成换水',
    content: '换水约 20%，补充除氯水。',
    occurredAt: DateTime(2026, 7, 20, 16, 0),
  ),
  PetRecord(
    id: 'record-reptile-1',
    petId: 'pet-reptile',
    type: PetRecordType.temperature,
    title: '温区检查',
    valueLabel: '热端 31℃',
    occurredAt: DateTime(2026, 7, 25, 9, 0),
  ),
  PetRecord(
    id: 'record-reptile-2',
    petId: 'pet-reptile',
    type: PetRecordType.feeding,
    title: '晚间喂食',
    content: '进食 4 只杜比亚。',
    occurredAt: DateTime(2026, 7, 24, 20, 30),
  ),
  PetRecord(
    id: 'record-reptile-3',
    petId: 'pet-reptile',
    type: PetRecordType.shed,
    title: '完成蜕皮',
    content: '蜕皮完整，趾端无残留。',
    occurredAt: DateTime(2026, 7, 21, 21, 0),
  ),
  PetRecord(
    id: 'record-small-1',
    petId: 'pet-small',
    type: PetRecordType.activity,
    title: '夜间跑轮',
    content: '活动积极，跑轮约 40 分钟。',
    occurredAt: DateTime(2026, 7, 24, 23, 10),
  ),
  PetRecord(
    id: 'record-small-2',
    petId: 'pet-small',
    type: PetRecordType.cageCleaning,
    title: '局部更换垫材',
    content: '清理厕所区并补充纸棉。',
    occurredAt: DateTime(2026, 7, 23, 17, 50),
  ),
  PetRecord(
    id: 'record-small-3',
    petId: 'pet-small',
    type: PetRecordType.weight,
    title: '本周体重',
    valueLabel: '142 g',
    occurredAt: DateTime(2026, 7, 22, 21, 0),
  ),
];

final mockReminders = <PetReminder>[
  PetReminder(
    id: 'reminder-cat-1',
    petId: 'pet-cat',
    type: 'drinking',
    title: '清洗饮水机',
    dueAt: DateTime(2026, 7, 25, 19),
    scheduleLabel: '每 3 天',
  ),
  PetReminder(
    id: 'reminder-cat-2',
    petId: 'pet-cat',
    type: 'deworming',
    title: '确认下次驱虫',
    dueAt: DateTime(2026, 7, 28, 9),
    scheduleLabel: '单次',
  ),
  PetReminder(
    id: 'reminder-dog-1',
    petId: 'pet-dog',
    type: 'walk',
    title: '傍晚散步',
    dueAt: DateTime(2026, 7, 25, 18, 30),
    scheduleLabel: '每天',
  ),
  PetReminder(
    id: 'reminder-dog-2',
    petId: 'pet-dog',
    type: 'nail_trim',
    title: '检查指甲长度',
    dueAt: DateTime(2026, 7, 27, 10),
    scheduleLabel: '每 14 天',
  ),
  PetReminder(
    id: 'reminder-bird-1',
    petId: 'pet-bird',
    type: 'water_change',
    title: '更换饮水',
    dueAt: DateTime(2026, 7, 25, 17),
    scheduleLabel: '每天',
  ),
  PetReminder(
    id: 'reminder-bird-2',
    petId: 'pet-bird',
    type: 'enclosure_cleaning',
    title: '清洁鸟笼底盘',
    dueAt: DateTime(2026, 7, 26, 10),
    scheduleLabel: '每 2 天',
  ),
  PetReminder(
    id: 'reminder-aquarium-1',
    petId: 'pet-aquarium',
    type: 'water_quality',
    title: '复测水质',
    dueAt: DateTime(2026, 7, 25, 20),
    scheduleLabel: '每周',
  ),
  PetReminder(
    id: 'reminder-aquarium-2',
    petId: 'pet-aquarium',
    type: 'water_change',
    title: '计划换水 20%',
    dueAt: DateTime(2026, 7, 27, 16),
    scheduleLabel: '每 7 天',
  ),
  PetReminder(
    id: 'reminder-reptile-1',
    petId: 'pet-reptile',
    type: 'lighting_check',
    title: '检查加热与灯具',
    dueAt: DateTime(2026, 7, 25, 18),
    scheduleLabel: '每天',
  ),
  PetReminder(
    id: 'reminder-reptile-2',
    petId: 'pet-reptile',
    type: 'enclosure_cleaning',
    title: '清理饲养箱',
    dueAt: DateTime(2026, 7, 26, 11),
    scheduleLabel: '每周',
  ),
  PetReminder(
    id: 'reminder-small-1',
    petId: 'pet-small',
    type: 'drinking',
    title: '检查饮水器',
    dueAt: DateTime(2026, 7, 25, 19),
    scheduleLabel: '每天',
  ),
  PetReminder(
    id: 'reminder-small-2',
    petId: 'pet-small',
    type: 'enclosure_cleaning',
    title: '清理厕所区',
    dueAt: DateTime(2026, 7, 26, 17),
    scheduleLabel: '每 2 天',
  ),
];

final mockGuideCategories = <GuideCategory>[
  const GuideCategory(id: 'cat-diet', name: '饮食与饮水', species: PetSpecies.cat),
  const GuideCategory(id: 'cat-care', name: '清洁与护理', species: PetSpecies.cat),
  const GuideCategory(id: 'dog-walk', name: '遛弯与运动', species: PetSpecies.dog),
  const GuideCategory(id: 'dog-care', name: '健康与护理', species: PetSpecies.dog),
  const GuideCategory(id: 'bird-home', name: '鸟笼与环境', species: PetSpecies.bird),
  const GuideCategory(id: 'bird-diet', name: '饮食与饮水', species: PetSpecies.bird),
  const GuideCategory(
    id: 'aqua-water',
    name: '水质与循环',
    species: PetSpecies.aquatic,
  ),
  const GuideCategory(
    id: 'aqua-care',
    name: '换水与维护',
    species: PetSpecies.aquatic,
  ),
  const GuideCategory(
    id: 'reptile-env',
    name: '温湿度与光照',
    species: PetSpecies.reptile,
  ),
  const GuideCategory(
    id: 'reptile-shed',
    name: '蜕皮与观察',
    species: PetSpecies.reptile,
  ),
  const GuideCategory(
    id: 'small-home',
    name: '笼舍与垫材',
    species: PetSpecies.other,
  ),
  const GuideCategory(
    id: 'small-diet',
    name: '饮食与磨牙',
    species: PetSpecies.rodent,
  ),
];

final mockGuides = <GuideArticle>[
  GuideArticle(
    id: 'guide-cat-water',
    species: PetSpecies.cat,
    categoryId: 'cat-diet',
    title: '让猫咪更愿意喝水的环境布置',
    summary: '从水碗位置、材质与清洁频率入手，建立更舒适的饮水环境。',
    content:
        '## 先从环境理解饮水\n\n'
        '猫咪可能会因为容器太窄、位置嘈杂、水不够新鲜而减少主动饮水。布置的目标不是强迫它喝水，而是提供几个安静、干净且容易接近的选择。\n\n'
        '## 可以这样布置\n\n'
        '1. 在常活动的不同区域放置两到三个饮水点，与猫砂盆和食盆保持适当距离。\n'
        '2. 优先尝试宽口、稳定、容易彻底清洗的容器，水面不要紧贴胡须。\n'
        '3. 每天换水并冲洗容器，定期检查边缘、底部是否有黏滑残留。\n'
        '4. 改变容器或位置时一次只调整一项，观察几天再判断是否更合适。\n\n'
        '## 日常观察\n\n'
        '- 记录饮水次数只能帮助看趋势，不代表精确饮水量。\n'
        '- 同时留意食欲、排尿次数、尿团大小、精神和体重变化。\n'
        '- 多猫家庭要确保每只猫都能在不受打扰的位置接近水源。\n\n'
        '## 常见误区与求助时机\n\n'
        '不要为了增加饮水而频繁添加未经确认适合的调味品，也不要用一天的观察下结论。若饮水或排尿突然明显变化，或伴随呕吐、乏力、拒食等情况，应停止自行试验并尽快联系专业兽医。',
    updatedAt: DateTime(2026, 7, 18),
    coverColorValue: 0xFFF6D5A4,
    tags: const ['饮水', '环境'],
  ),
  GuideArticle(
    id: 'guide-cat-brush',
    species: PetSpecies.cat,
    categoryId: 'cat-care',
    title: '短毛猫的温和梳毛节奏',
    summary: '用短而稳定的护理时间减少拉扯，也更容易观察皮肤与被毛。',
    content:
        '## 为什么要把时间缩短\n\n'
        '短毛猫不一定喜欢长时间被固定。几分钟、可预测、随时能暂停的护理，更容易建立稳定习惯，也方便你顺手观察被毛和皮肤。\n\n'
        '## 温和梳毛步骤\n\n'
        '1. 先让猫咪自行闻梳具，在情绪放松时从背部或身体侧面开始。\n'
        '2. 顺着毛发生长方向轻梳，避开腹部、尾根等当下明显抗拒的位置。\n'
        '3. 每次只进行几分钟，在猫咪仍平静时结束，不必追求一次梳完。\n'
        '4. 发现小结时用手指轻轻分开；拉扯感明显就暂停，不强行剪除。\n\n'
        '## 观察与记录\n\n'
        '- 比较左右两侧掉毛量和皮肤状态。\n'
        '- 留意红肿、皮屑、结痂、局部稀疏、反复舔咬或触碰疼痛。\n'
        '- 记录使用的梳具和猫咪可接受的时长，逐步找到合适节奏。\n\n'
        '## 不要这样做\n\n'
        '不要压住持续挣扎的猫咪，也不要贴着皮肤盲目剪毛结。若皮肤异常持续、面积扩大，或猫咪明显疼痛、精神食欲改变，应停止护理并寻求专业帮助。',
    updatedAt: DateTime(2026, 7, 14),
    coverColorValue: 0xFFEFC5A2,
    tags: const ['梳毛', '日常护理'],
  ),
  GuideArticle(
    id: 'guide-dog-summer-walk',
    species: PetSpecies.dog,
    categoryId: 'dog-walk',
    title: '夏季散步的时间与地面检查',
    summary: '避开高温时段，出门前先确认地面温度并准备饮水。',
    content:
        '## 出门前先判断环境\n\n'
        '夏季散步的重点是降低热负荷，而不是完成固定里程。清晨或日落后通常更凉爽，但仍要结合当天温度、湿度、地面和犬只状态判断。\n\n'
        '## 出门前检查\n\n'
        '1. 用手背短暂接触准备行走的地面；明显烫手时改时间或选择阴凉路线。\n'
        '2. 准备清水和便携水碗，路线尽量有阴影并保留提前返回的选择。\n'
        '3. 老年犬、幼犬、短鼻犬或有基础疾病的犬只，应采用更保守的活动安排。\n'
        '4. 先用较慢速度热身，不在高温环境进行突然冲刺或长时间追逐。\n\n'
        '## 途中看什么\n\n'
        '- 留意喘息是否快速加重、步态是否迟缓、是否频繁寻找阴影或拒绝前进。\n'
        '- 适时停下休息和少量饮水，不以拉拽方式要求继续。\n'
        '- 回家后观察脚掌、精神、饮水和恢复速度。\n\n'
        '## 需要立即停止的情况\n\n'
        '若出现站立不稳、反应迟钝、异常大量流涎、呕吐或呼吸困难，应立刻停止运动，转移到安全凉爽处并尽快联系专业兽医。不要把固定散步时长当作所有犬只都适用的标准。',
    updatedAt: DateTime(2026, 7, 20),
    coverColorValue: 0xFFF1B982,
    tags: const ['散步', '夏季'],
  ),
  GuideArticle(
    id: 'guide-dog-paws',
    species: PetSpecies.dog,
    categoryId: 'dog-care',
    title: '散步后的脚掌快速检查',
    summary: '一分钟查看趾间、肉垫和指甲，及时发现异物与磨损。',
    content:
        '## 为什么回家后要看一眼\n\n'
        '草籽、碎石、黏附物和细小擦伤容易藏在趾间。散步后用一分钟检查，可以在犬只还没有反复舔咬前发现变化。\n\n'
        '## 快速检查顺序\n\n'
        '1. 让犬只站在稳定、不打滑的位置，先观察四肢承重是否一致。\n'
        '2. 用微湿软布擦去表面尘土，再依次查看肉垫、趾间、指甲和足背。\n'
        '3. 对比左右脚，留意红肿、裂口、异物、异常气味和触碰回避。\n'
        '4. 擦干潮湿部位，并记录异常发生在哪只脚和大致位置。\n\n'
        '## 常见错误\n\n'
        '- 不要用刺激性清洁剂反复擦洗正常脚掌。\n'
        '- 不要在犬只疼痛挣扎时强行深挖趾间异物。\n'
        '- 不要因为表面没有伤口就忽略持续舔脚或跛行。\n\n'
        '## 什么时候求助\n\n'
        '轻微灰尘清洁后可继续观察；若持续跛行、明显肿胀、出血、指甲断裂、异物嵌得较深或触碰时疼痛明显，应限制活动并及时就医。',
    updatedAt: DateTime(2026, 7, 11),
    coverColorValue: 0xFFE8C49A,
    tags: const ['脚掌', '护理'],
  ),
  GuideArticle(
    id: 'guide-bird-cage',
    species: PetSpecies.bird,
    categoryId: 'bird-home',
    title: '鸟笼清洁的轻量日程',
    summary: '把每日局部清洁和定期全面清洁分开，减少环境波动。',
    content:
        '## 清洁不等于每天彻底翻新\n\n'
        '鸟类对环境变化和挥发性气味较敏感。把每日局部整理与周期性全面清洁分开，既能减少污染，也能避免不必要的频繁搬动。\n\n'
        '## 轻量日程示例\n\n'
        '1. 每天更换饮水并清洗食水具，移除明显潮湿或污染物。\n'
        '2. 查看底盘和常用栖木，记录粪便外观、数量和落点是否有明显变化。\n'
        '3. 按实际污染程度清洁底盘、栖木和笼体接缝，不机械套用固定天数。\n'
        '4. 全面清洁时先把鸟安置在安全区域，完成冲洗、干燥和通风后再放回。\n\n'
        '## 安全重点\n\n'
        '- 避免香氛、喷雾和强刺激气味进入鸟所在空间。\n'
        '- 清洁用品不得残留在可啄咬表面，湿滑栖木应完全干燥。\n'
        '- 清洁前后检查门扣、玩具连接处和破损金属丝。\n\n'
        '## 何时暂停自行处理\n\n'
        '若鸟出现呼吸异常、持续蓬羽、拒食，或粪便变化伴随精神下降，应停止使用新清洁用品、保留近期记录，并联系具备鸟类经验的专业兽医。',
    updatedAt: DateTime(2026, 7, 19),
    coverColorValue: 0xFFF4DA91,
    tags: const ['鸟笼', '清洁'],
  ),
  GuideArticle(
    id: 'guide-bird-molt',
    species: PetSpecies.bird,
    categoryId: 'bird-diet',
    title: '换羽期的记录重点',
    summary: '通过体重、食欲、精神和羽毛完整度，区分正常变化与异常信号。',
    content:
        '## 先看整体状态\n\n'
        '换羽会带来羽毛数量变化，但不能只看地面掉了多少羽毛。体重、食欲、活动、睡眠和新羽生长情况放在一起记录，才更容易发现偏离平时的变化。\n\n'
        '## 建议记录方法\n\n'
        '1. 在相近时段、相同秤具上称重，避免用单次小波动下结论。\n'
        '2. 简要记录进食、饮水、精神和互动意愿，保持原有稳定作息。\n'
        '3. 观察新羽是否顺利展开，是否存在出血、反复啄咬或局部空缺。\n'
        '4. 清洁时留意羽毛分布和粪便变化，但不频繁改变笼舍布置。\n\n'
        '## 常见误区\n\n'
        '- 不因掉羽增加就自行大量添加补充剂。\n'
        '- 不强行拆开正在生长的新羽，也不反复抓握检查。\n'
        '- 不把所有大面积脱羽都解释为正常换羽。\n\n'
        '## 需要专业帮助时\n\n'
        '若体重持续下降、拒食、明显嗜睡、出血、大面积异常脱羽或皮肤损伤，应尽快联系具备鸟类经验的专业兽医。本文只提供观察和记录思路，不判断具体病因。',
    updatedAt: DateTime(2026, 7, 16),
    coverColorValue: 0xFFEBD6A8,
    tags: const ['换羽', '观察'],
  ),
  GuideArticle(
    id: 'guide-aqua-cycle',
    species: PetSpecies.aquatic,
    categoryId: 'aqua-water',
    title: '用一组数据看懂鱼缸水质',
    summary: '把温度、pH、氨、亚硝酸盐和硝酸盐放在同一条时间线上观察。',
    content:
        '## 为什么要看一组数据\n\n'
        '单次检测只是当下切片。把温度、pH、氨、亚硝酸盐、硝酸盐与近期喂食、换水和过滤维护放在同一时间线上，更容易辨认趋势和操作后的变化。\n\n'
        '## 建立记录顺序\n\n'
        '1. 固定大致采样位置和记录单位，先查看试剂有效期并按说明操作。\n'
        '2. 同一次记录中写下关键检测值、检测时间和水温。\n'
        '3. 补充当天喂食、换水比例、过滤维护、新增生物等背景事件。\n'
        '4. 与同一鱼缸自己的历史范围比较，不用其他鱼缸的单一数值直接套用。\n\n'
        '## 出现异常读数时\n\n'
        '- 先复核试剂、采样容器、读取时间和单位，必要时重复检测。\n'
        '- 同时观察水体气味、浑浊度、设备运行和缸内生物行为。\n'
        '- 避免在原因不清时连续叠加多种处理，防止产生更大波动。\n\n'
        '## 安全边界\n\n'
        '不同水生物种、缸体阶段和当地水源适用范围不同。本示例不提供统一目标数值；若出现集中浮头、异常死亡、设备故障或读数持续异常，应尽快查阅可靠物种资料并寻求有经验的专业支持。',
    updatedAt: DateTime(2026, 7, 21),
    coverColorValue: 0xFF9FD5DF,
    tags: const ['水质', '记录'],
  ),
  GuideArticle(
    id: 'guide-aqua-water-change',
    species: PetSpecies.aquatic,
    categoryId: 'aqua-care',
    title: '稳定换水比大幅波动更重要',
    summary: '记录换水比例、温差和处理方式，让维护更可复盘。',
    content:
        '## 稳定比追求固定比例更重要\n\n'
        '换水是维护手段，不是越多越好。合适比例取决于缸体成熟度、生物密度、过滤、喂食和水质趋势，因此记录过程比照搬一个百分比更可靠。\n\n'
        '## 换水前后怎么记\n\n'
        '1. 换水前记录温度、关键检测值和缸内生物状态。\n'
        '2. 确认新水来源及必要处理方式，并尽量缩小新旧水温差。\n'
        '3. 缓慢加入新水，避免直接冲击底床、生物或尚未固定的造景。\n'
        '4. 写下实际换水比例、过滤是否维护以及换水后的检测和行为变化。\n\n'
        '## 日常观察\n\n'
        '- 查看过滤和加热设备是否恢复正常运行。\n'
        '- 观察游姿、呼吸、躲藏和进食是否与平时一致。\n'
        '- 将异常与近期过量喂食、新增生物或清洗滤材等事件一起回顾。\n\n'
        '## 常见错误\n\n'
        '不要同时大幅换水、彻底清洗滤材和重做底床，也不要仅凭水看起来清澈就忽略检测趋势。出现明显应激或持续异常时，应停止叠加操作，先确认设备与水源并寻求可靠的水族专业支持。',
    updatedAt: DateTime(2026, 7, 17),
    coverColorValue: 0xFFB6DCE4,
    tags: const ['换水', '维护'],
  ),
  GuideArticle(
    id: 'guide-reptile-gradient',
    species: PetSpecies.reptile,
    categoryId: 'reptile-env',
    title: '用温度梯度代替单点温度',
    summary: '同时记录热端、冷端和夜间温度，帮助爬宠自主调节。',
    content:
        '## 为什么不能只看一个温度\n\n'
        '爬宠通常需要在不同温区之间移动来调节状态。只读取热源旁或箱体中央的一个数值，无法说明冷端、躲避处和夜间环境是否合适。\n\n'
        '## 建立温区记录\n\n'
        '1. 明确热端、冷端、主要躲避处和测量高度，并保持测点一致。\n'
        '2. 分别记录白天稳定后的温度与夜间最低变化，不只看设备设定值。\n'
        '3. 定期核对探头是否松动、被覆盖或过度靠近热源。\n'
        '4. 把温度与进食、活动、躲藏和蜕皮记录放在一起看趋势。\n\n'
        '## 调整时注意\n\n'
        '- 一次只做有限调整并观察，不让整个箱体同时升温。\n'
        '- 热源应有可靠控制与防烫隔离，不能让动物直接接触。\n'
        '- 不根据品种名称猜测目标范围，应查阅具体物种和生命阶段资料。\n\n'
        '## 安全边界\n\n'
        '本地演示只说明记录方法，不给出具体物种温度标准。若设备失控、动物持续拒食、反应异常或出现疑似灼伤，应立即排除危险热源并咨询具备异宠经验的专业人员。',
    updatedAt: DateTime(2026, 7, 22),
    coverColorValue: 0xFFBFD8A9,
    tags: const ['温度', '饲养箱'],
  ),
  GuideArticle(
    id: 'guide-reptile-shed',
    species: PetSpecies.reptile,
    categoryId: 'reptile-shed',
    title: '蜕皮完成后的三处观察',
    summary: '重点查看趾端、尾尖与眼部周围，避免残留被忽略。',
    content:
        '## 完成蜕皮后再做一次检查\n\n'
        '完整蜕皮结束后，趾端、尾尖和眼部周围是较容易遗漏的位置。检查应以观察为主，避免为了看清而长时间抓握或强行翻动动物。\n\n'
        '## 三处观察顺序\n\n'
        '1. 先在正常活动时观察步态、攀爬和眼部外观。\n'
        '2. 在安全光线下查看趾端是否有环状残留，左右进行对比。\n'
        '3. 查看尾尖颜色和形态是否与平时一致，再观察眼周是否仍有残片。\n'
        '4. 记录蜕皮日期、完整程度、环境湿度与近期进食，便于后续比较。\n\n'
        '## 不要强行处理\n\n'
        '- 不直接撕扯紧贴皮肤的残皮。\n'
        '- 不使用未经确认安全的油剂、药物或高温浸泡。\n'
        '- 不为提高湿度而让整个环境长期潮湿，应依据具体物种需求调整。\n\n'
        '## 何时寻求帮助\n\n'
        '若残留持续、趾端或尾尖红肿变色、眼部异常、活动受限，或动物明显抗拒触碰，应停止自行处理，并联系具备异宠经验的专业兽医，同时复核环境和设施记录。',
    updatedAt: DateTime(2026, 7, 13),
    coverColorValue: 0xFFCFE0B8,
    tags: const ['蜕皮', '观察'],
  ),
  GuideArticle(
    id: 'guide-small-bedding',
    species: PetSpecies.other,
    categoryId: 'small-home',
    title: '垫材更换也要保留熟悉气味',
    summary: '局部清洁与分区维护，可以减少笼养伙伴面对环境突变的压力。',
    content:
        '## 为什么保留一点熟悉感\n\n'
        '对依赖气味认识环境的笼养伙伴来说，频繁把笼舍彻底变成陌生空间可能增加紧张。分区维护能及时清除污染，同时保留安全、干燥区域的熟悉气味。\n\n'
        '## 分区更换步骤\n\n'
        '1. 每天查看饮水处、厕所区、藏食点和睡眠区，优先移除潮湿或明显污染部分。\n'
        '2. 补入适合当前类群、低粉尘且无强香味的新垫材。\n'
        '3. 需要全面整理时，将少量干净旧垫材放回原有活动区，而不是保留污染材料。\n'
        '4. 恢复躲避、饮水和进食设施的大致位置，再观察动物是否能正常使用。\n\n'
        '## 日常观察\n\n'
        '- 留意打喷嚏、眼鼻分泌物、足底发红、皮肤瘙痒和异常气味。\n'
        '- 记录垫材种类、更换范围和动物的躲藏、筑巢或活动变化。\n'
        '- 不同兔、龙猫等需求不同，不用同一种材料规则套用全部其它伙伴。\n\n'
        '## 需要停止使用时\n\n'
        '出现明显扬尘、刺激性气味、潮湿结块或动物持续呼吸和皮肤异常时，应停止使用该材料、保持环境通风，并按具体动物类型咨询专业兽医。',
    updatedAt: DateTime(2026, 7, 15),
    coverColorValue: 0xFFE2C49E,
    tags: const ['垫材', '笼舍'],
  ),
  GuideArticle(
    id: 'guide-small-night',
    species: PetSpecies.rodent,
    categoryId: 'small-diet',
    title: '夜行鼠类的安静观察法',
    summary: '把称重、进食和活动记录放到合适时段，减少白天打扰。',
    content:
        '## 选择动物自然清醒的时段\n\n'
        '仓鼠等夜行或晨昏活动的鼠类，白天长时间休息并不一定代表异常。把称重、进食检查和互动安排在自然苏醒后，更容易看到真实状态，也能减少被反复唤醒的压力。\n\n'
        '## 安静观察步骤\n\n'
        '1. 傍晚先远距离观察是否按平常时间离巢、整理毛发和探索。\n'
        '2. 在相近时段检查食物、水和排泄，并记录明显变化。\n'
        '3. 需要称重时使用稳定容器，快速完成后让动物返回熟悉环境。\n'
        '4. 记录跑轮、啃咬、挖掘等活动趋势，不以单个晚上判断健康。\n\n'
        '## 减少干扰\n\n'
        '- 白天避免为了互动频繁掀开窝材或强行唤醒。\n'
        '- 夜间保持正常明暗节律，不用持续强光照射观察。\n'
        '- 多只动物的管理方式应依据具体物种，不自行混养。\n\n'
        '## 什么时候需要关注\n\n'
        '若在通常活跃时段持续不出巢，并伴随拒食、体重下降、呼吸异常、腹泻或行动困难，应减少抓握、保留观察记录，并尽快联系熟悉该类鼠类的专业兽医。',
    updatedAt: DateTime(2026, 7, 12),
    coverColorValue: 0xFFD8B895,
    tags: const ['作息', '观察'],
  ),
];

final mockPhotos = <PetPhoto>[
  for (final pet in mockPets)
    PetPhoto(
      id: 'photo-${pet.id}',
      petId: pet.id,
      createdAt: DateTime(2026, 7, 20),
      colorValue: pet.avatarColorValue,
      caption: '${pet.name}的七月记录',
    ),
];

const quickActionsBySpecies = <PetSpecies, List<String>>{
  PetSpecies.cat: ['喂食', '饮水', '排便', '体重', '驱虫'],
  PetSpecies.dog: ['喂食', '饮水', '散步', '排便', '体重'],
  PetSpecies.bird: ['喂食', '饮水', '鸟笼清洁', '换羽', '体重'],
  PetSpecies.aquatic: ['喂食', '水温', '换水', '水质', '鱼缸清洁'],
  PetSpecies.reptile: ['喂食', '温度', '湿度', '蜕皮', '灯具检查'],
  PetSpecies.turtle: ['喂食', '环境温度', '清洁', '体重', '活动观察'],
  PetSpecies.rodent: ['喂食', '饮水', '笼舍清洁', '体重', '活动情况'],
  PetSpecies.other: ['日常', '饮水', '体重', '健康', '活动观察'],
};
