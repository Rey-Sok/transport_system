export type NotificationType = "booking" | "alert" | "system" | "payment";

export interface Notification {
  id: string;
  type: NotificationType;
  title: string;
  message: string;
  time: string;
  read: boolean;
}

export const MOCK_NOTIFICATIONS: Notification[] = [
  { id: "N-001", type: "booking", title: "ការកក់សំបុត្រថ្មី", message: "ចាន់ លីន បានកក់សំបុត្រ ភ្នំពេញ → សៀមរាប សម្រាប់ 19 វិច្ឆិកា 2026", time: "5 នាទីមុន", read: false },
  { id: "N-002", type: "payment", title: "ការទូទាត់ជោគជ័យ", message: "បានទទួលការទូទាត់ $15 សម្រាប់ការកក់ #BK-20481", time: "12 នាទីមុន", read: false },
  { id: "N-003", type: "alert", title: "ការជូនដំណឹងខ្ទង់ 1", message: "ការជួសជុល BUS-004 ត្រូវបានកំណត់ពេលថ្ងៃស្អែក 08:00 ព្រឹក", time: "1 ម៉ោងមុន", read: false },
  { id: "N-004", type: "booking", title: "ការកក់ត្រូវបានបោះបង់", message: "ការកក់ #BK-20480 ត្រូវបានបោះបង់ដោយ ទេព វណ្ណ", time: "2 ម៉ោងមុន", read: true },
  { id: "N-005", type: "system", title: "ធ្វើបច្ចុប្បន្នភាពប្រព័ន្ធ", message: "ប្រព័ន្ធ CamRide ត្រូវបានធ្វើបច្ចុប្បន្នភាពទៅកំណែ 2.1.0 ដោយជោគជ័យ", time: "3 ម៉ោងមុន", read: true },
  { id: "N-006", type: "payment", title: "ការទូទាត់ជោគជ័យ", message: "បានទទួលការទូទាត់ $22 សម្រាប់ការកក់ #BK-20479", time: "4 ម៉ោងមុន", read: true },
  { id: "N-007", type: "alert", title: "ប័ណ្ណបើកបរជិតផុតកំណត់", message: "ប័ណ្ណបើកបររបស់ ភីរ៉ូ សំអាង នឹងផុតកំណត់ 5 សីហា 2025", time: "5 ម៉ោងមុន", read: true },
  { id: "N-008", type: "booking", title: "ការកក់សំបុត្រថ្មី", message: "គង់ ពិសី បានកក់សំបុត្រ ភ្នំពេញ → កំពត", time: "6 ម៉ោងមុន", read: true },
  { id: "N-009", type: "system", title: "ការបម្រុងទុកទិន្នន័យ", message: "ការបម្រុងទុកទិន្នន័យប្រចាំថ្ងៃបានបញ្ចប់ដោយជោគជ័យ", time: "8 ម៉ោងមុន", read: true },
  { id: "N-010", type: "booking", title: "ការកក់សំបុត្រថ្មី", message: "ហេង សំរិទ្ធ បានកក់សំបុត្រ ភ្នំពេញ → ព្រះសីហនុ", time: "10 ម៉ោងមុន", read: true },
  { id: "N-011", type: "alert", title: "យានជំនិះចំណុះទាប", message: "BUS-001 មានចំណុះ 42/45 (93%) — ត្រូវការការត្រួតពិនិត្យ", time: "12 ម៉ោងមុន", read: true },
  { id: "N-012", type: "payment", title: "ការទូទាត់ជោគជ័យ", message: "បានទទួលការទូទាត់ $12 សម្រាប់ការកក់ #BK-20478", time: "1 ថ្ងៃមុន", read: true },
];
