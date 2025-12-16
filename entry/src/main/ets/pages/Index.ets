// 1. 定義資料模型 (Model)
class NoteItem {
  id: number;
  title: string;
  content: string;

  constructor(title: string, content: string) {
    this.id = Date.now(); // 使用時間戳當作唯一 ID
    this.title = title;
    this.content = content;
  }
}

// 2. 自定義彈窗元件 (Custom Dialog)
// 用於「新增」和「編輯」
@CustomDialog
struct InfoDialog {
  controller: CustomDialogController;
  // 用來接收外部傳入的初始值（如果是編輯模式）
  titleText: string = '';
  contentText: string = '';
  // 回調函數：當使用者點擊確認時，把輸入的資料傳回去
  confirm: (title: string, content: string) => void = () => {};

  build() {
    Column({ space: 15 }) {
      Text('資訊編輯').fontSize(20).fontWeight(FontWeight.Bold)

      // 標題輸入框
      TextInput({ placeholder: '請輸入標題', text: this.titleText })
        .onChange((value) => { this.titleText = value })

      // 內容輸入框
      TextInput({ placeholder: '請輸入內容細節', text: this.contentText })
        .height(60)
        .onChange((value) => { this.contentText = value })

      // 按鈕區
      Row({ space: 20 }) {
        Button('取消')
          .backgroundColor(Color.Gray)
          .onClick(() => {
            this.controller.close();
          })
        Button('確認')
          .onClick(() => {
            if (this.titleText && this.contentText) {
              this.confirm(this.titleText, this.contentText);
              this.controller.close();
            }
          })
      }
    }
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(10)
  }
}

// 3. 主頁面 (Main Page)
@Entry
@Component
struct Index {
  // 核心資料來源
  @State notes: NoteItem[] = [
    new NoteItem('範例標題', '這是一條測試數據，試著左滑刪除我！'),
    new NoteItem('開發筆記', 'HarmonyOS 使用 ArkTS 語言開發。')
  ];

  // 用於暫存正在編輯的項目 ID (如果是新增則為 -1)
  editingId: number = -1;

  // 定義彈窗控制器
  dialogController: CustomDialogController | null = null;

  // 開啟彈窗的函數
  openDialog(title: string, content: string, isEdit: boolean, id: number = -1) {
    this.editingId = id;
    this.dialogController = new CustomDialogController({
      builder: InfoDialog({
        titleText: title,
        contentText: content,
        confirm: (newTitle, newContent) => {
          this.handleSave(newTitle, newContent);
        }
      }),
      autoCancel: true
    });
    this.dialogController.open();
  }

  // 處理儲存邏輯 (新增或更新)
  handleSave(title: string, content: string) {
    if (this.editingId === -1) {
      // --- Create (新增) ---
      const newItem = new NoteItem(title, content);
      this.notes.push(newItem);
    } else {
      // --- Update (修改) ---
      // 找到原本的項目並更新
      // 注意：直接修改陣列內的物件屬性可能不會觸發 UI 更新，建議替換物件或使用 @Observed (進階)
      // 這裡使用簡單的替換方法：
      const index = this.notes.findIndex(item => item.id === this.editingId);
      if (index !== -1) {
        this.notes[index] = new NoteItem(title, content); // 替換新物件觸發更新
        this.notes[index].id = this.editingId; // 保持 ID 不變
      }
    }
  }

  // 構建刪除按鈕 (SwipeAction)
  @Builder itemEnd(index: number) {
    Button({ type: ButtonType.Circle }) {
      Text('X')
       // 系統內建刪除圖示，若無顯示可改用 Text('X')
        .width(20)
        .height(20)

    }
    .backgroundColor(Color.Red)
    .width(40)
    .height(40)
    .margin({ left: 10 })
    .onClick(() => {
      // --- Delete (刪除) ---
      this.notes.splice(index, 1);
    })
  }

  build() {
    Column() {
      // 標題列
      Text('資訊管理')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .padding(20)
        .backgroundColor('#F1F3F5')

      // --- Read (列表展示) ---
      List({ space: 10 }) {
        ForEach(this.notes, (item: NoteItem, index: number) => {
          ListItem() {
            Column({ space: 5 }) {
              Text(item.title)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
              Text(item.content)
                .fontSize(14)
                .fontColor(Color.Gray)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(15)
            .backgroundColor(Color.White)
            .borderRadius(8)
            .shadow({ radius: 4, color: '#ededed', offsetX: 2, offsetY: 2 })
          }
          .swipeAction({ end: this.itemEnd(index) }) // 左滑刪除功能
          .onClick(() => {
            // 點擊項目進行修改
            this.openDialog(item.title, item.content, true, item.id);
          })
        })
      }
      .width('100%')
      .layoutWeight(1) // 佔據剩餘高度
      .padding(10)

      // 底部新增按鈕
      Button('+ 新增筆記')
        .width('80%')
        .height(50)
        .fontSize(18)
        .margin({ bottom: 20 })
        .onClick(() => {
          this.openDialog('', '', false);
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F8F8')
  }
}