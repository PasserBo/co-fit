/// 运动日历一天的热度(纯函数):当天完成的卡越多越深。
enum CalendarHeat { none, low, mid, high }

/// 到这么多张算中档 / 高档。分档是显示上的约定,不是数据。
const calendarHeatMidFrom = 2;
const calendarHeatHighFrom = 4;

CalendarHeat calendarHeatOf(int count) {
  if (count <= 0) {
    return CalendarHeat.none;
  }
  if (count < calendarHeatMidFrom) {
    return CalendarHeat.low;
  }
  return count < calendarHeatHighFrom ? CalendarHeat.mid : CalendarHeat.high;
}
