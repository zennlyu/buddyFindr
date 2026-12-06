import zh_CN from "ant-design-vue/lib/date-picker/locale/zh_CN";
//引入element-ui 语言包
import elementEN from 'element-ui/lib/locale/lang/en'
import elementZH from 'element-ui/lib/locale/lang/zh-CN'

export const messages = {
    EN: {
        expire: "Session Expired. Please login again",
        $:'$',
        LoginSignin: 'Login / Sign in',
        SignUpin: 'Sign Up / In',
        email: 'Email*',
        emails: 'Email',
        phone: 'Phone',
        code: 'Code',
        send: 'Send',
        OrContinueWith: 'Or continue with',
        hi: 'Hi',
        listInfo:'Add pets or things that are compatible with Followcat and they will aprear here.',
        lost: 'Lost',
        safe: 'Safe',
        saveSuccessfully: 'Save Successfully',
        deletedSuccessfully: 'Deleted Successfully',
        ok: 'OK',
        cancel: 'Cancel',
        selectColor: 'Select Tag Color',
        accountSetting: 'Account setting',
        accountInfo: 'Fill up / edit your personal information, so that you can be contacted.',
        // accountInfo: '请填写您的联系方式。当宝贝丢失时，他人扫描二维码即可与您取得联系',
        myName: 'My name',
        mobile:'Mobile',
        emailError:'Email format error',
        mobileError:'Phone format error',
        set:'Set',
        profile:'Profile*',
        name:'Name*',
        intro:'Intro*',
        photos:'Photos*',
        title:'Title*',
        describe:'Describe*',
        lostDatePlace:'Lost Date/ Place',
        dateofLost:'Date of Lost*',
        placeofLost:'Place of Lost*',
        rewards:'Rewards*',
        negotiable:'Negotiable',
        lostInfo:'Lost info',
        lostDescription:'Lost Description',
        upTo:'Up to 200 words',
        save:'Save',
        enterRemuneration:'Enter remuneration',
        PleaseInputNumber:'Please input number',
        fillInfo: 'Please fill up the information',
        fillName: 'Please fill up the Name',
        fillIntro: 'Please fill up the Intro',
        fillPhotos: 'Please fill up the Photos',
        fillPhone: 'Please fill up the Phone',
        fillEmail: 'Please fill up the Email and check the format',
        fillEmailFormat: "Please fill up the right email format",
        error: 'Error',
        addEdit: 'Add/ Edit',
        yourThing: 'your pet or thing',
        noMorePhotos: "No more than 4 photos",
        call: "Call",
        shareTo: "Share to",
        lostTime: "Lost at",
        noScan: "If the current browser cannot scan the code, please switch to another browser and try",
        automatically: "Put the QR code in the box and it can be scanned automatically",
        breedsOrOther: "Breeds or other information",
        logout: "Log out",
        agreeInfo: "By signing up, you greee to our",
        agreeInfoClick: "Terms, Privacy policy, and Cookie use",
        invalidAddress: "Invalid address",
        selectAddress: "Please select an address",
        sureDelete: "Are you sure delete",
        away: "mile away",
        pickProfile: "Pick a profile",
        pick: "Pick",
        up4: "Up to 4",
        delete: "Delete",
        switchSafe: "You have switched your pet into safe mode. Missing descriptions will be hidden",
        switchLost: "Has your pet lost? Please fill in the lost details, so it will be seen by more people",
        tagColor: "Tag Color",
        enterInt: "please enter an integer",
        scanInfo: "Please use built-in QR scanner on your phone to add new item",
        notBind: "Tag is unbind",
        keyNotExist: "Verification Code error",
        lostDateInput: "1-1-2000",
        emailAlreadyRegistered: "E-mail has already been registered",
        mapClickWarning: "Please click map to select position",
        agreeGeneral:  "Before registering as a user, please read this \"Terms of Use, Privacy Agreement and Cookie Policy\" (hereinafter referred to as \"Agreement\") carefully to ensure that you fully understand the terms of this agreement. Please read carefully and choose to accept or not accept this agreement. Your registration, login, use and other behaviors will be deemed to accept this agreement and agree to be bound by the terms of this agreement. This agreement stipulates the rights and obligations between Suimao Technology Co., Ltd. (hereinafter referred to as \"Suimao Technology\") and the user regarding the use of \"followcat\" web service (hereinafter referred to as \"service\"). \"User\" refers to the individual who registers, logs in and uses this service. This agreement may be updated by Suimao Technology at any time. Once the updated agreement terms are published, they will replace the original agreement terms without further notice. After modifying the terms of the agreement, if the user does not accept the revised terms, please stop using the followcat web service immediately, and the user's continued use of this service will be deemed to accept the revised agreement.\n",
            agreeOfficial: "1. Protection of users' personal privacy information\n" +
            "1. If Suimao Technology finds or receives reports or complaints from others that the user violates this agreement, Suimao Technology has the right to review and delete relevant content, including but not limited to user profiles and published messages (such as looking for cat messages) at any time without notice., delete, and impose penalties including but not limited to warnings, account bans, and function bans on illegal accounts depending on the seriousness of the circumstances, and notify users of the processing results.\n" +
            "2. Users who have been banned for violating the user agreement can contact Suimao Technology by themselves. Among them, users who have been banned from functions will automatically resume the banned functions after the ban period expires. Banned users can submit an Appeal, and Suimao Technology will review the Appeal and decide whether to change the punishment measures at its own reasonable judgment.\n" +
            "3. The user understands and agrees that Suimao Technology has the right to punish the violation of relevant laws and regulations or the provisions of this agreement according to reasonable judgment, take appropriate legal actions against any user who violates the law and regulations, and save relevant information in accordance with laws and regulations to report to the relevant Department, etc., the user shall bear all legal responsibilities arising therefrom.\n" +
            "4. The user understands and agrees that due to the user's violation of this agreement, any claim, request or loss claimed by any third party, including reasonable attorney fees, the user shall compensate Suimao Technology, the cooperative company and the affiliated company, and keep it from damage.\n" +
            "5. Suimao Technology's data privacy principles:\n" +
            "(1) We value and respect the personal data entrusted to us.\n" +
            "(2) We aim to be transparent and accountable about how we process personal data in our care, as guided by law.\n" +
            "(3) We insist on and respect the privacy rights given to consumers and customers.\n" +
            "(4) We are committed to continuously improving our privacy and security practices.\n" +
            "6. A cookie is a small text file that is downloaded to your computer's hard drive or stored in the memory of your web browser when you visit our website. Cookies help us understand what information and business preferences you may have. Cookies also help us improve the performance of our website and your experience. With cookies, we can also remember your preferences and track trends and patterns of visitors navigating our website. By using this service, you agree to our use of cookies.\n" +
            "\n" +
            "2. User Published Content Specification\n" +
            "1. The content described in this article refers to any content produced, uploaded, copied, published and disseminated by the user during the use of this service, including but not limited to account profile photo, name, user description and other registration information and authentication materials, or text, voice, pictures, videos, graphics, etc. to send, reply or automatically reply to messages and related linked pages, as well as other content generated by the use of the account or this service.\n" +
            "2. Users are not allowed to use the \"followcat\" account or this service to produce, upload, copy, publish, and disseminate content prohibited by the following laws, regulations and policies:\n" +
            "(1) Those who oppose the basic principles established by the Constitution;\n" +
            "(2) Inciting Ethnic Hatred, Ethnic Discrimination, or undermining ethnic unity;\n" +
            "(3) Undermining the state's religious policy and promoting cults and feudal superstition;\n" +
            "(4) Spreading rumors, disrupting social order, and undermining social stability;\n" +
            "(5) Spreading obscenity, pornography, gambling, violence, murder, terror or instigating crimes;\n" +
            "(6) Insulting or slandering others, infringing upon the legitimate rights and interests of others;\n" +
            "(7) Information containing other content prohibited by laws and administrative regulations;\n" +
            "3. Users are not allowed to use the \"followcat\" account or this service to produce, upload, copy, publish, and disseminate the following content that interferes with the normal operation of Suimao Technology and infringes the legitimate rights and interests of other users or third parties:\n" +
            "(1) Containing abusive, intimidating or threatening content;\n" +
            "(2) Contains Harassment, Spam Advertisement, Malicious Information or Deceptive Information;\n" +
            "(3) Involving the privacy, personal information or data of others;\n" +
            "(4) infringing on the legitimate rights of others such as reputation rights, portrait rights, intellectual property rights, trade secrets, etc.;\n" +
            "(5) Contains other information that interferes with the normal operation of the service and infringes the legitimate rights and interests of other users or third parties;\n" +
            "3. Rules of use\n" +
            "1. Any content transmitted or published by users in or through this service does not reflect or represent, nor shall it be regarded as reflecting or representing the views, positions or policies of Suimao Technology, and Suimao Technology does not assume any responsibility for this.\n" +
            "2. Users are not allowed to use the \"Suimao Technology\" account or this service to do the following:\n" +
            "(1) Submitting or publishing misinformation, or stealing profile photos or materials of others, impersonating or using the name of others;\n" +
            "(2) Forcing or inducing other users to pay attention, click on linked pages or share information;\n" +
            "(3) Falsifying facts or concealing the truth in order to mislead or deceive others;\n" +
            "(4) Using technical means to establish fake accounts in batches;\n" +
            "(5) Using the \"followcat\" account or this service to engage in any illegal or criminal activities;\n" +
            "(6) To produce, publish, operate or disseminate methods and tools related to the above acts, whether or not these acts are for commercial purposes;\n" +
            "(7) Other acts that violate laws and regulations, infringe the legitimate rights and interests of other users, interfere with the normal operation of Suimao Technology or are not expressly authorized by this service.\n" +
            "3. The user shall be solely responsible for the authenticity, legality, harmlessness, accuracy, validity, etc. of the information transmitted using the \"followcat\" account or this service. Any legal responsibility related to the information disseminated by the user shall be borne by the user. It has nothing to do with Suimao Technology. If any damage is caused to Suimao Technology or a third party, the user shall compensate according to law.\n" +
            "4. The services provided by Suimao Technology may include advertisements, and the user agrees to display the advertisements provided by Suimao Technology and third-party suppliers and partners during use. Except as expressly provided by laws and regulations, the user shall be responsible for the transactions conducted according to the advertising information, and Suimao Technology shall not be liable for any loss or damage suffered by the user due to the transaction based on the advertising information or the content provided by the aforementioned advertiser.\n" +
            "5. Although users can seek and access information about finding pets through the service, please note that Suimao Technology does not directly provide or publish such messages. Such messages are only published by users. This service only provides a platform for publishing, and the authenticity of its content is the responsibility of the posted user and bears the relevant responsibilities arising therefrom. The consequences of relying on any information provided or discovered by this service are entirely at your own risk. Followcat is not responsible for any damage or loss related to finding pets obtained through this service.\n" +
            "4. Others\n" +
            "The copyright of this Agreement is owned by Suimao Technology, and Suimao Technology reserves all rights to interpret this Agreement.\n" +
            "2. The validity, interpretation and settlement of disputes of this agreement shall be governed by the laws of various countries. If any disputes or disputes arise between the user and Suimao Technology, they should first be resolved through friendly negotiation. If the negotiation fails, the user agrees to submit the dispute or dispute to the people's court with jurisdiction in the place where Suimao Technology has domicile jurisdiction.\n" +
            "3. Any provision of this agreement is invalid or without Feasibility for any reason, and the remaining provisions are still valid and binding on both parties.\n" +
            "The copyright of this Agreement is owned by Suimao Technology, and Suimao Technology reserves all rights to interpret this Agreement.",
        ...elementEN,
    },
    CN: {
        expire: "鉴权过期，请重新登录",
        $:'￥',
        LoginSignin: '登录/注册',
        SignUpin: '登录/注册',
        email: '邮箱*',
        emails: '邮箱',
        phone: '手机',
        code: '验证码',
        send: '发送',
        OrContinueWith: '第三方登录',
        hi: '你好',
        listInfo:'可在此处添加你的重要宠物/物件，随后它将显示在下面卡片中。',
        lost: '丢失',
        safe: '安全',
        saveSuccessfully: '保存成功',
        deletedSuccessfully: '删除成功',
        ok: '确认',
        cancel: '取消',
        selectColor: '选择颜色',
        accountSetting: '账户设置',
        accountInfo: '请填写您的联系方式。当宝贝丢失时，他人扫描二维码即可与您取得联系',
        myName: '称呼*',
        mobile: '电话*',
        emailError:'邮箱格式错误',
        mobileError:'请填写正确的手机号',
        set:'设置',
        profile:'头像*',
        name:'名字*',
        intro:'简介*',
        photos:'照片*',
        title:'标题',
        describe:'描述',
        lostDatePlace:'丢失日期/地点',
        dateofLost:'丢失日期',
        placeofLost:'丢失地点',
        rewards:'报酬',
        negotiable: '面议',
        lostInfo: '丢失信息',
        lostDescription: '丢失描述',
        upTo: '最多200个字符',
        save: '保存',
        enterRemuneration: '输入报酬',
        PleaseInputNumber: '请输入金额',
        fillInfo: '请填写信息',
        fillName: '请填写名称',
        fillIntro: '请填写描述',
        fillPhotos: '请选择照片',
        fillPhone: '请填写电话',
        fillEmail: '请填写邮箱并确定格式正确',
        fillEmailFormat: "请填写正确的邮箱格式",
        error: '错误',
        addEdit: '添加/修改',
        yourThing: '你的宠物或物件',
        noMorePhotos: "不能超过4张图片",
        call: "打电话给",
        shareTo: "分享到",
        lostTime: "丢失于",
        noScan: '如果当前浏览器无法扫码, 请切换到其他浏览器并重试',
        automatically: "将二维码放入盒子，可以自动扫描",
        breedsOrOther: "品种或其他简介",
        logout: '退出登录',
        agreeInfo: "注册则默认您同意我们的",
        agreeInfoClick: "使用条例、隐私协议和Cookie使用",
        invalidAddress: "无效地址",
        selectAddress: "请选择地址",
        sureDelete: "确认要删除",
        away: "公里远",
        pickProfile: "选择头像",
        pick: "选择",
        up4: "最多4张",
        delete: "删除吗",
        switchSafe: "您已将宠物切换为安全模式，丢失描述等将会被隐藏",
        switchLost: "您的宠物已丢失？请填写丢失详情，它将被更多人看到",
        tagColor: "猫盾颜色",
        enterInt: "请输入整数",
        scanInfo: "请使用手机自带的智能扫码工具扫描，添加宝贝",
        mapClickWarning: "请点击地图选择丢失位置",
        notBind: "该吊牌尚未被绑定",
        keyNotExist: "验证码错误",
        lostDateInput: "2000-1-1",
        emailAlreadyRegistered: "邮箱不可重复注册",
        agreeGeneral: "在此特别提醒您（用户）在注册成为用户之前，请认真阅读本《使用条例、隐私协议及Cookie 政策》（以下简称“协议”），确保您充分理解本协议中各条款。请您审慎阅读并选择接受或不接受本协议。您的注册、登录、使用等行为将视为对本协议的接受，并同意接受本协议各项条款的约束。",
        agreeOfficial:
            "一、用户个人隐私信息保护\n" +
            "1. 如果随猫科技发现或收到他人举报或投诉用户违反本协议约定的，随猫科技有权不经通知随时对相关内容，包括但不限于用户资料、发布的消息（如找猫消息）进行审查、删除，并视情节轻重对违规账号处以包括但不限于警告、账号封禁 、功能封禁 的处罚，且通知用户处理结果。\n" +
            "2. 因违反用户协议被封禁的用户，可以自行与随猫科技联系。其中，被实施功能封禁的用户会在封禁期届满后自动恢复被封禁功能。被封禁用户可提交申诉，随猫科技将对申诉进行审查，并自行合理判断决定是否变更处罚措施。\n" +
            "3. 用户理解并同意，随猫科技有权依合理判断对违反有关法律法规或本协议规定的行为进行处罚，对违法违规的任何用户采取适当的法律行动，并依据法律法规保存有关信息向有关部门报告等，用户应承担由此而产生的一切法律责任。\n" +
            "4. 用户理解并同意，因用户违反本协议约定，导致或产生的任何第三方主张的任何索赔、要求或损失，包括合理的律师费，用户应当赔偿随猫科技与合作公司、关联公司，并使之免受损害。\n" +
            "5.随猫科技的数据隐私原则：\n" +
            "（1）我们重视并尊重委托给我们的个人数据。\n" +
            "（2）我们的目标是在法律的指导下，对我们如何处理我们照顾的个人数据保持透明和负责。\n" +
            "（3）我们坚持并尊重给予消费者、客户的隐私权。\n" +
            "（4）我们致力于不断改进我们的隐私和安全实践。\n" +
            "6.Cookie 是在您访问我们的网站时下载到您计算机的硬盘中或存储在您的 Web 浏览器内存中的一种小型文本文件。Cookie 帮助我们了解您可能拥有哪些信息和业务喜好。Cookie 还可以帮助我们改善我们网站的性能和您的使用体验。利用 Cookie，我们还可以记住您的偏好设置，并跟踪访客浏览我们网站的趋势和模式。使用本服务，意味着您同意我们对Cookie使用。\n" +
            "\n" +
            "二、用户发布内容规范\n" +
            "1. 本条所述内容是指用户使用本服务的过程中所制作、上载、复制、发布、传播的任何内容，包括但不限于账号头像、名称、用户说明等注册信息及认证资料，或文字、语音、图片、视频、图文等发送、回复或自动回复消息和相关链接页面，以及其他使用账号或本服务所产生的内容。\n" +
            "2. 用户不得利用“followcat”账号或本服务制作、上载、复制、发布、传播如下法律、法规和政策禁止的内容：\n" +
            "(1) 反对宪法所确定的基本原则的；\n" +
            "(2) 煽动民族仇恨、民族歧视，破坏民族团结的；\n" +
            "(3) 破坏国家宗教政策，宣扬邪教和封建迷信的；\n" +
            "(4) 散布谣言，扰乱社会秩序，破坏社会稳定的；\n" +
            "(5) 散布淫秽、色情、赌博、暴力、凶杀、恐怖或者教唆犯罪的；\n" +
            "(6) 侮辱或者诽谤他人，侵害他人合法权益的；\n" +
            "(7) 含有法律、行政法规禁止的其他内容的信息；\n" +
            "3. 用户不得利用“followcat”账号或本服务制作、上载、复制、发布、传播如下干扰随猫科技正常运营，以及侵犯其他用户或第三方合法权益的内容：\n" +
            "(1) 含有辱骂、恐吓、威胁内容的；\n" +
            "(2) 含有骚扰、垃圾广告、恶意信息、诱骗信息的；\n" +
            "(3) 涉及他人隐私、个人信息或资料的；\n" +
            "(4) 侵害他人名誉权、肖像权、知识产权、商业秘密等合法权利的；\n" +
            "(5) 含有其他干扰本服务正常运营和侵犯其他用户或第三方合法权益内容的信息；\n\n" +
            "三、 使用规则\n" +
            "1. 用户在本服务中或通过本服务所传送、发布的任何内容并不反映或代表，也不得被视为反映或代表随猫科技的观点、立场或政策，随猫科技对此不承担任何责任。\n" +
            "2. 用户不得利用“随猫科技”账号或本服务进行如下行为：\n" +
            "(1) 提交、发布虚假信息，或盗用他人头像或资料，冒充、利用他人名义的；\n" +
            "(2) 强制、诱导其他用户关注、点击链接页面或分享信息的；\n" +
            "(3) 虚构事实、隐瞒真相以误导、欺骗他人的；\n" +
            "(4) 利用技术手段批量建立虚假账号的；\n" +
            "(5) 利用“followcat”账号或本服务从事任何违法犯罪活动的；\n" +
            "(6) 制作、发布与以上行为相关的方法、工具，或对此类方法、工具进行运营或传播，无论这些行为是否为商业目的；\n" +
            "(7) 其他违反法律法规规定、侵犯其他用户合法权益、干扰随猫科技正常运营或本服务未明示授权的行为。\n" +
            "3. 用户须对利用“followcat”账号或本服务传送信息的真实性、合法性、无害性、准确性、有效性等全权负责，与用户所传播的信息相关的任何法律责任由用户自行承担，与随猫科技无关。 如因此给随猫科技或第三方造成损害的，用户应当依法予以赔偿。\n" +
            "4. 随猫科技提供的服务中可能包括广告，用户同意在使用过程中显示随猫科技和第三方供应商、合作伙伴提供的广告。除法律法规明确规定外，用户应自行对依该广告信息进行的交易负责， 对用户因依该广告信息进行的交易或前述广告商提供的内容而遭受的损失或损害，随猫科技不承担任何责任。\n" +
            "5.虽然用户可以通过服务寻求和访问有关寻找宠物的信息，但请注意，随猫科技不直接提供或发布此类消息,此类消息仅由用户个人发布，本服务仅提供发布的平台，其内容真实性由发布的用户负责并承担由此造成的相关责任。依赖本服务提供或发现的任何信息引发的后果完全由您自行承担风险。对于通过本服务获得的任何关于寻找宠物造成的相关损害或损失，followcat概不负责。\n\n" +
            "四、 其他\n" +
            "1. 本《协议》版权由随猫科技所有，随猫科技保留一切对本《协议》解释的权利。\n" +
            "2. 本协议的效力、解释及纠纷的解决，适用于各国法律。若用户和随猫科技之间发生任何纠纷或争议，首先应友好协商解决，协商不成的，用户同意将纠纷或争议提交随猫科技住所地有管辖权的人民法院管辖。\n" +
            "3. 本协议的任何条款无论因何种原因无效或不具可执行性，其余条款仍有效，对双方具有约束力。\n" +
            "本《协议》版权由随猫科技所有，随猫科技保留一切对本《协议》解释的权利。",
        ...zh_CN,
        ...elementZH
    }
}
