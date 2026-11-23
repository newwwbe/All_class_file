library(caret)
library(rpart)
library(rpart.plot)
library(skimr)
library(pROC)

df <- read.csv("2class.csv")
skim(df)
df$class <- as.factor(df$class)

set.seed(123)
train_indices <- createDataPartition(df$class, p = 0.8, list = FALSE)
train_data <- df[train_indices, ]
test_data  <- df[-train_indices, ]

control_params <- rpart.control(cp = 0.01, maxdepth = 5, minsplit = 10)
tree_model <- rpart(class ~ ., data = train_data, method = "class", control = control_params)
summary(tree_model)
rpart.plot(tree_model)

predicted_probs <- predict(tree_model, test_data, type = "prob")[, 1]
predicted_classes <- ifelse(predicted_probs > 0.5, "A", "B")
predicted_classes <- factor(predicted_classes, levels = levels(test_data$class))

confusion_matrix <- confusionMatrix(predicted_classes, test_data$class)
print(confusion_matrix)

roc_curve <- roc(test_data$class, predicted_probs)
plot(roc_curve)
auc(roc_curve)


df3 <- read.csv("3class.csv")
skim(df3)
df3$class <- as.factor(df3$class)

set.seed(123)
train_indices3 <- createDataPartition(df3$class, p = 0.8, list = FALSE)
train_data3 <- df3[train_indices3, ]
test_data3  <- df3[-train_indices3, ]

tree_model3 <- rpart(class ~ ., data = train_data3, method = "class", control = control_params)
summary(tree_model3)
rpart.plot(tree_model3)

predicted_probs3 <- predict(tree_model3, test_data3, type = "prob")
predicted_classes3 <- colnames(predicted_probs3)[max.col(predicted_probs3, ties.method = "first")]
predicted_classes3 <- factor(predicted_classes3, levels = levels(test_data3$class))

confusion_matrix3 <- confusionMatrix(predicted_classes3, test_data3$class)
print(confusion_matrix3)

roc_multi <- multiclass.roc(test_data3$class, predicted_probs3)
auc(roc_multi)
