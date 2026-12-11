// Generated from the string table shared by every Hibira Chat UI kit
// (iOS, Android, Flutter, React Native). Keep the keys in step.

/// Every text the chat UI shows. Copy a built-in with [copyWith] to change it.
class ChatStrings {
  const ChatStrings({
    required this.chats,
    required this.noConversations,
    required this.noMessages,
    required this.placeholder,
    required this.send,
    required this.attach,
    required this.typingOne,
    required this.typingMany,
    required this.edited,
    required this.deleted,
    required this.seen,
    required this.today,
    required this.yesterday,
    required this.loading,
    required this.react,
    required this.copy,
    required this.edit,
    required this.delete,
    required this.translate,
    required this.report,
    required this.cancel,
    required this.save,
    required this.editing,
    required this.closed,
    required this.retry,
    required this.loadError,
    required this.sendError,
    required this.attachment,
    required this.you,
    required this.reported,
    this.reply = 'Reply',
    this.replyingTo = 'Replying to {name}',
    this.pin = 'Pin',
    this.unpin = 'Unpin',
    this.pinned = 'Pinned',
    this.forward = 'Forward',
    this.forwardedFrom = 'Forwarded from {name}',
    this.quoteDeleted = 'The original message was deleted',
    this.search = 'Search',
    this.searchPlaceholder = 'Search messages',
    this.noResults = 'No messages match',
  });

  final String chats;
  final String noConversations;
  final String noMessages;
  final String placeholder;
  final String send;
  final String attach;
  final String typingOne;
  final String typingMany;
  final String edited;
  final String deleted;
  final String seen;
  final String today;
  final String yesterday;
  final String loading;
  final String react;
  final String copy;
  final String edit;
  final String delete;
  final String translate;
  final String report;
  final String cancel;
  final String save;
  final String editing;
  final String closed;
  final String retry;
  final String loadError;
  final String sendError;
  final String attachment;
  final String you;
  final String reported;
  final String reply;
  final String replyingTo;
  final String pin;
  final String unpin;
  final String pinned;
  final String forward;
  final String forwardedFrom;
  final String quoteDeleted;
  final String search;
  final String searchPlaceholder;
  final String noResults;

  /// Fills `{name}` / `{count}` placeholders.
  String format(String template, Map<String, Object> vars) => vars.entries.fold(
    template,
    (s, e) => s.replaceAll('{${e.key}}', '${e.value}'),
  );

  ChatStrings copyWith({
    String? chats,
    String? noConversations,
    String? noMessages,
    String? placeholder,
    String? send,
    String? attach,
    String? typingOne,
    String? typingMany,
    String? edited,
    String? deleted,
    String? seen,
    String? today,
    String? yesterday,
    String? loading,
    String? react,
    String? copy,
    String? edit,
    String? delete,
    String? translate,
    String? report,
    String? cancel,
    String? save,
    String? editing,
    String? closed,
    String? retry,
    String? loadError,
    String? sendError,
    String? attachment,
    String? you,
    String? reported,
    String? reply,
    String? replyingTo,
    String? pin,
    String? unpin,
    String? pinned,
    String? forward,
    String? forwardedFrom,
    String? quoteDeleted,
    String? search,
    String? searchPlaceholder,
    String? noResults,
  }) => ChatStrings(
    chats: chats ?? this.chats,
    noConversations: noConversations ?? this.noConversations,
    noMessages: noMessages ?? this.noMessages,
    placeholder: placeholder ?? this.placeholder,
    send: send ?? this.send,
    attach: attach ?? this.attach,
    typingOne: typingOne ?? this.typingOne,
    typingMany: typingMany ?? this.typingMany,
    edited: edited ?? this.edited,
    deleted: deleted ?? this.deleted,
    seen: seen ?? this.seen,
    today: today ?? this.today,
    yesterday: yesterday ?? this.yesterday,
    loading: loading ?? this.loading,
    react: react ?? this.react,
    copy: copy ?? this.copy,
    edit: edit ?? this.edit,
    delete: delete ?? this.delete,
    translate: translate ?? this.translate,
    report: report ?? this.report,
    cancel: cancel ?? this.cancel,
    save: save ?? this.save,
    editing: editing ?? this.editing,
    closed: closed ?? this.closed,
    retry: retry ?? this.retry,
    loadError: loadError ?? this.loadError,
    sendError: sendError ?? this.sendError,
    attachment: attachment ?? this.attachment,
    you: you ?? this.you,
    reported: reported ?? this.reported,
    reply: reply ?? this.reply,
    replyingTo: replyingTo ?? this.replyingTo,
    pin: pin ?? this.pin,
    unpin: unpin ?? this.unpin,
    pinned: pinned ?? this.pinned,
    forward: forward ?? this.forward,
    forwardedFrom: forwardedFrom ?? this.forwardedFrom,
    quoteDeleted: quoteDeleted ?? this.quoteDeleted,
    search: search ?? this.search,
    searchPlaceholder: searchPlaceholder ?? this.searchPlaceholder,
    noResults: noResults ?? this.noResults,
  );

  /// en
  static const english = ChatStrings(
    chats: 'Chats',
    noConversations: 'No conversations yet',
    noMessages: 'No messages yet. Say hello!',
    placeholder: 'Message',
    send: 'Send',
    attach: 'Attach a file',
    typingOne: '{name} is typing…',
    typingMany: '{count} people are typing…',
    edited: 'edited',
    deleted: 'This message was deleted',
    seen: 'Seen',
    today: 'Today',
    yesterday: 'Yesterday',
    loading: 'Loading…',
    react: 'React',
    copy: 'Copy',
    edit: 'Edit',
    delete: 'Delete',
    translate: 'Translate',
    report: 'Report',
    cancel: 'Cancel',
    save: 'Save',
    editing: 'Editing message',
    closed: 'This conversation has ended',
    retry: 'Retry',
    loadError: 'Couldn\'t load messages',
    sendError: 'Couldn\'t send. Tap to retry.',
    attachment: 'Attachment',
    you: 'You',
    reported: 'Reported. Thanks for letting us know.',
    reply: 'Reply',
    replyingTo: 'Replying to {name}',
    pin: 'Pin',
    unpin: 'Unpin',
    pinned: 'Pinned',
    forward: 'Forward',
    forwardedFrom: 'Forwarded from {name}',
    quoteDeleted: 'The original message was deleted',
    search: 'Search',
    searchPlaceholder: 'Search messages',
    noResults: 'No messages match',
  );

  /// zh-TW
  static const traditionalChinese = ChatStrings(
    chats: '聊天',
    noConversations: '還沒有任何對話',
    noMessages: '還沒有訊息，打聲招呼吧！',
    placeholder: '輸入訊息',
    send: '傳送',
    attach: '附加檔案',
    typingOne: '{name} 正在輸入…',
    typingMany: '{count} 個人正在輸入…',
    edited: '已編輯',
    deleted: '這則訊息已刪除',
    seen: '已讀',
    today: '今天',
    yesterday: '昨天',
    loading: '載入中…',
    react: '表情回應',
    copy: '複製',
    edit: '編輯',
    delete: '刪除',
    translate: '翻譯',
    report: '檢舉',
    cancel: '取消',
    save: '儲存',
    editing: '正在編輯訊息',
    closed: '這個對話已結束',
    retry: '重試',
    loadError: '訊息載入失敗',
    sendError: '傳送失敗，點一下重試',
    attachment: '附件',
    you: '你',
    reported: '已收到檢舉，謝謝你告訴我們。',
    reply: '回覆',
    replyingTo: '回覆 {name}',
    pin: '釘選',
    unpin: '取消釘選',
    pinned: '已釘選',
    forward: '轉傳',
    forwardedFrom: '轉傳自 {name}',
    quoteDeleted: '原訊息已刪除',
    search: '搜尋',
    searchPlaceholder: '搜尋訊息',
    noResults: '找不到符合的訊息',
  );

  /// zh-CN
  static const simplifiedChinese = ChatStrings(
    chats: '聊天',
    noConversations: '还没有任何对话',
    noMessages: '还没有消息，打个招呼吧！',
    placeholder: '输入消息',
    send: '发送',
    attach: '添加附件',
    typingOne: '{name} 正在输入…',
    typingMany: '{count} 人正在输入…',
    edited: '已编辑',
    deleted: '此消息已删除',
    seen: '已读',
    today: '今天',
    yesterday: '昨天',
    loading: '加载中…',
    react: '回应',
    copy: '复制',
    edit: '编辑',
    delete: '删除',
    translate: '翻译',
    report: '举报',
    cancel: '取消',
    save: '保存',
    editing: '正在编辑消息',
    closed: '此对话已结束',
    retry: '重试',
    loadError: '消息加载失败',
    sendError: '发送失败，点击重试',
    attachment: '附件',
    you: '你',
    reported: '已收到举报，感谢反馈。',
    reply: '回复',
    replyingTo: '回复 {name}',
    pin: '置顶',
    unpin: '取消置顶',
    pinned: '已置顶',
    forward: '转发',
    forwardedFrom: '转发自 {name}',
    quoteDeleted: '原消息已删除',
    search: '搜索',
    searchPlaceholder: '搜索消息',
    noResults: '没有匹配的消息',
  );

  /// ja
  static const japanese = ChatStrings(
    chats: 'チャット',
    noConversations: 'まだ会話はありません',
    noMessages: 'まだメッセージはありません。あいさつしてみましょう！',
    placeholder: 'メッセージ',
    send: '送信',
    attach: 'ファイルを添付',
    typingOne: '{name}さんが入力中…',
    typingMany: '{count}人が入力中…',
    edited: '編集済み',
    deleted: 'このメッセージは削除されました',
    seen: '既読',
    today: '今日',
    yesterday: '昨日',
    loading: '読み込み中…',
    react: 'リアクション',
    copy: 'コピー',
    edit: '編集',
    delete: '削除',
    translate: '翻訳',
    report: '報告',
    cancel: 'キャンセル',
    save: '保存',
    editing: 'メッセージを編集中',
    closed: 'この会話は終了しました',
    retry: '再試行',
    loadError: 'メッセージを読み込めませんでした',
    sendError: '送信できませんでした。タップして再試行',
    attachment: '添付ファイル',
    you: 'あなた',
    reported: '報告を受け付けました。ありがとうございます。',
    reply: '返信',
    replyingTo: '{name} への返信',
    pin: 'ピン留め',
    unpin: 'ピン留めを外す',
    pinned: 'ピン留め中',
    forward: '転送',
    forwardedFrom: '{name} から転送',
    quoteDeleted: '元のメッセージは削除されました',
    search: '検索',
    searchPlaceholder: 'メッセージを検索',
    noResults: '一致するメッセージはありません',
  );

  /// ko
  static const korean = ChatStrings(
    chats: '채팅',
    noConversations: '아직 대화가 없습니다',
    noMessages: '아직 메시지가 없습니다. 인사해 보세요!',
    placeholder: '메시지',
    send: '보내기',
    attach: '파일 첨부',
    typingOne: '{name}님이 입력 중…',
    typingMany: '{count}명이 입력 중…',
    edited: '수정됨',
    deleted: '삭제된 메시지입니다',
    seen: '읽음',
    today: '오늘',
    yesterday: '어제',
    loading: '불러오는 중…',
    react: '반응',
    copy: '복사',
    edit: '수정',
    delete: '삭제',
    translate: '번역',
    report: '신고',
    cancel: '취소',
    save: '저장',
    editing: '메시지 수정 중',
    closed: '종료된 대화입니다',
    retry: '다시 시도',
    loadError: '메시지를 불러오지 못했습니다',
    sendError: '보내지 못했습니다. 눌러서 다시 시도',
    attachment: '첨부 파일',
    you: '나',
    reported: '신고가 접수되었습니다. 감사합니다.',
    reply: '답장',
    replyingTo: '{name}님에게 답장',
    pin: '고정',
    unpin: '고정 해제',
    pinned: '고정됨',
    forward: '전달',
    forwardedFrom: '{name}님의 메시지 전달',
    quoteDeleted: '원본 메시지가 삭제되었습니다',
    search: '검색',
    searchPlaceholder: '메시지 검색',
    noResults: '일치하는 메시지가 없습니다',
  );

  /// th
  static const thai = ChatStrings(
    chats: 'แชท',
    noConversations: 'ยังไม่มีการสนทนา',
    noMessages: 'ยังไม่มีข้อความ ทักทายกันเลย!',
    placeholder: 'ข้อความ',
    send: 'ส่ง',
    attach: 'แนบไฟล์',
    typingOne: '{name} กำลังพิมพ์…',
    typingMany: '{count} คนกำลังพิมพ์…',
    edited: 'แก้ไขแล้ว',
    deleted: 'ข้อความนี้ถูกลบแล้ว',
    seen: 'อ่านแล้ว',
    today: 'วันนี้',
    yesterday: 'เมื่อวาน',
    loading: 'กำลังโหลด…',
    react: 'แสดงความรู้สึก',
    copy: 'คัดลอก',
    edit: 'แก้ไข',
    delete: 'ลบ',
    translate: 'แปล',
    report: 'รายงาน',
    cancel: 'ยกเลิก',
    save: 'บันทึก',
    editing: 'กำลังแก้ไขข้อความ',
    closed: 'การสนทนานี้สิ้นสุดแล้ว',
    retry: 'ลองอีกครั้ง',
    loadError: 'โหลดข้อความไม่สำเร็จ',
    sendError: 'ส่งไม่สำเร็จ แตะเพื่อลองอีกครั้ง',
    attachment: 'ไฟล์แนบ',
    you: 'คุณ',
    reported: 'ได้รับรายงานแล้ว ขอบคุณที่แจ้งให้เราทราบ',
    reply: 'ตอบกลับ',
    replyingTo: 'ตอบกลับ {name}',
    pin: 'ปักหมุด',
    unpin: 'เลิกปักหมุด',
    pinned: 'ปักหมุดแล้ว',
    forward: 'ส่งต่อ',
    forwardedFrom: 'ส่งต่อจาก {name}',
    quoteDeleted: 'ข้อความต้นฉบับถูกลบแล้ว',
    search: 'ค้นหา',
    searchPlaceholder: 'ค้นหาข้อความ',
    noResults: 'ไม่พบข้อความที่ตรงกัน',
  );

  /// vi
  static const vietnamese = ChatStrings(
    chats: 'Trò chuyện',
    noConversations: 'Chưa có cuộc trò chuyện nào',
    noMessages: 'Chưa có tin nhắn. Hãy gửi lời chào!',
    placeholder: 'Tin nhắn',
    send: 'Gửi',
    attach: 'Đính kèm tệp',
    typingOne: '{name} đang nhập…',
    typingMany: '{count} người đang nhập…',
    edited: 'đã sửa',
    deleted: 'Tin nhắn này đã bị xóa',
    seen: 'Đã xem',
    today: 'Hôm nay',
    yesterday: 'Hôm qua',
    loading: 'Đang tải…',
    react: 'Bày tỏ cảm xúc',
    copy: 'Sao chép',
    edit: 'Sửa',
    delete: 'Xóa',
    translate: 'Dịch',
    report: 'Báo cáo',
    cancel: 'Hủy',
    save: 'Lưu',
    editing: 'Đang sửa tin nhắn',
    closed: 'Cuộc trò chuyện này đã kết thúc',
    retry: 'Thử lại',
    loadError: 'Không tải được tin nhắn',
    sendError: 'Không gửi được. Chạm để thử lại.',
    attachment: 'Tệp đính kèm',
    you: 'Bạn',
    reported: 'Đã gửi báo cáo. Cảm ơn bạn.',
    reply: 'Trả lời',
    replyingTo: 'Đang trả lời {name}',
    pin: 'Ghim',
    unpin: 'Bỏ ghim',
    pinned: 'Đã ghim',
    forward: 'Chuyển tiếp',
    forwardedFrom: 'Chuyển tiếp từ {name}',
    quoteDeleted: 'Tin nhắn gốc đã bị xóa',
    search: 'Tìm kiếm',
    searchPlaceholder: 'Tìm tin nhắn',
    noResults: 'Không có tin nhắn phù hợp',
  );

  /// The built-ins by language tag.
  static const all = <String, ChatStrings>{
    'en': english,
    'zh-TW': traditionalChinese,
    'zh-CN': simplifiedChinese,
    'ja': japanese,
    'ko': korean,
    'th': thai,
    'vi': vietnamese,
  };

  /// The built-in strings closest to a BCP 47 tag (English when none fits).
  static ChatStrings forLocale(String? tag) {
    if (tag == null) return english;
    final exact = all[tag];
    if (exact != null) return exact;
    final lower = tag.toLowerCase().replaceAll('_', '-');
    if (lower.startsWith('zh')) {
      return RegExp('hant|tw|hk|mo').hasMatch(lower)
          ? traditionalChinese
          : simplifiedChinese;
    }
    return all[lower.split('-').first] ?? english;
  }
}
