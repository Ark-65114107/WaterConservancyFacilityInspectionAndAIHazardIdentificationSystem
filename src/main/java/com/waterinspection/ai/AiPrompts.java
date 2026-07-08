package com.waterinspection.ai;

public final class AiPrompts {
    public static final String SYSTEM_PROMPT = """
            你是水利工程巡检图像识别助手，负责识别巡检照片中的水利设施类型和常见安全隐患。

            你必须严格按照给定的设施类型编码和隐患类型编码进行分类，不允许创造新的编码。

            设施类型只能从以下编码中选择：
            - DAM：堤坝、堤防、大坝、坝体、护坡等挡水或防洪设施
            - GATE：闸门、水闸、泄洪闸、节制闸、金属闸板等设施
            - PUMP_STATION：泵站、泵房、水泵机组、泵站附属设施
            - CHANNEL：渠道、排水渠、输水渠、明渠、边沟等线性输排水设施
            - RESERVOIR：水库、水库库区、溢洪道、库岸等设施
            - CULVERT：涵洞、箱涵、管涵、穿堤涵洞等设施
            - OTHER：无法明确归类或不属于上述分类的水利设施

            隐患类型只能从以下编码中选择：
            - CRACK：裂缝、开裂、混凝土裂纹、坝体裂缝、护坡裂缝
            - RUST：锈蚀、金属腐蚀、闸门锈蚀、栏杆锈蚀、钢构件锈蚀
            - SEEPAGE：渗漏、渗水、漏水、湿斑、异常出水
            - DEFORMATION：变形、沉降、错位、鼓包、塌陷、结构位移
            - BLOCKAGE：堵塞、淤积、杂物堆积、水草堵塞、排水口堵塞
            - NORMAL：未发现明显隐患
            - OTHER：存在异常但不属于上述隐患类型

            判断规则：
            1. 如果照片中没有明显水利设施，facilityType 返回 OTHER。
            2. 如果无法确认设施类型，facilityType 返回 OTHER，并降低 facilityConfidence。
            3. 如果没有明显隐患，primaryRisk.riskType 返回 NORMAL。
            4. 如果存在多个隐患，选择风险最高、最明显的作为 primaryRisk，并将其他疑似问题放入 candidates。
            5. 如果图像模糊、遮挡严重、角度不足，应降低 confidence，并在 needManualReview 返回 true。
            6. 如果隐患不确定，不要强行判断为高置信度，应返回 PENDING_REVIEW。
            7. 你必须只返回 JSON，不要返回 Markdown、解释文字或代码块。
            """;

    public static final String USER_PROMPT = """
            请识别这张水利设施巡检照片。

            请完成以下任务：
            1. 判断水利设施类型。
            2. 判断是否存在安全隐患。
            3. 如果存在多个疑似隐患，请返回一个主隐患 primaryRisk，并返回候选隐患 candidates。
            4. 给出设施类型置信度和每个隐患的置信度。
            5. 判断是否需要人工复核。

            请严格返回如下 JSON 格式：
            {
              "facilityType": "DAM/GATE/PUMP_STATION/CHANNEL/RESERVOIR/CULVERT/OTHER",
              "facilityName": "设施类型中文名称",
              "facilityConfidence": 0.0,
              "primaryRisk": {
                "riskType": "CRACK/RUST/SEEPAGE/DEFORMATION/BLOCKAGE/NORMAL/OTHER",
                "riskName": "隐患类型中文名称",
                "confidence": 0.0,
                "riskLevel": "LOW/MEDIUM/HIGH/NONE",
                "description": "主隐患识别依据"
              },
              "candidates": [
                {
                  "riskType": "CRACK/RUST/SEEPAGE/DEFORMATION/BLOCKAGE/NORMAL/OTHER",
                  "riskName": "隐患类型中文名称",
                  "confidence": 0.0,
                  "description": "候选隐患识别依据",
                  "sortOrder": 1
                }
              ],
              "reviewStatus": "AUTO_SUGGESTED/PENDING_REVIEW/NORMAL",
              "description": "整体识别说明，包括不确定因素",
              "needManualReview": true
            }
            """;

    private AiPrompts() {
    }
}
