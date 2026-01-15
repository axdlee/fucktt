#!/bin/bash

# 解析lcov.info并计算覆盖率

if [ ! -f "coverage/lcov.info" ]; then
    echo "❌ 覆盖率文件不存在: coverage/lcov.info"
    exit 1
fi

# 提取所有LF（Lines Found）和LH（Lines Hit）
total_lines=$(grep "^LF:" coverage/lcov.info | awk -F: '{sum += $2} END {print sum}')
hit_lines=$(grep "^LH:" coverage/lcov.info | awk -F: '{sum += $2} END {print sum}')

# 提取所有FNF（Functions Found）和FNH（Functions Hit）
total_functions=$(grep "^FNF:" coverage/lcov.info | awk -F: '{sum += $2} END {print sum}')
hit_functions=$(grep "^FNH:" coverage/lcov.info | awk -F: '{sum += $2} END {print sum}')

# 计算覆盖率
if [ "$total_lines" -gt 0 ]; then
    line_coverage=$(awk "BEGIN {printf \"%.2f\", ($hit_lines / $total_lines) * 100}")
else
    line_coverage="0.00"
fi

if [ "$total_functions" -gt 0 ]; then
    function_coverage=$(awk "BEGIN {printf \"%.2f\", ($hit_functions / $total_functions) * 100}")
else
    function_coverage="0.00"
fi

# 统计文件数量
file_count=$(grep "^SF:" coverage/lcov.info | wc -l | tr -d ' ')

# 输出结果
echo "========================================"
echo "📊 代码覆盖率报告"
echo "========================================"
echo ""
echo "文件数量: $file_count"
echo ""
echo "📈 覆盖率统计:"
echo "  行覆盖率: $hit_lines / $total_lines = ${line_coverage}%"
echo "  函数覆盖率: $hit_functions / $total_functions = ${function_coverage}%"
echo ""
echo "========================================"
echo ""

# 检查是否达到75%目标
threshold=75
if (( $(echo "$line_coverage >= $threshold" | bc -l) )); then
    echo "✅ 覆盖率达标！当前 ${line_coverage}% >= 目标 ${threshold}%"
    exit 0
else
    gap=$(awk "BEGIN {printf \"%.2f\", $threshold - $line_coverage}")
    echo "⚠️  覆盖率未达标！当前 ${line_coverage}% < 目标 ${threshold}%"
    echo "   需要提升 ${gap}% 才能达到目标"
    exit 1
fi
