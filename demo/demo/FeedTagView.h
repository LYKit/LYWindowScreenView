//
//  FeedTagView.h
//  demo
//
//  Created by zhaoxueliang on 2024/9/14.
//  Copyright © 2024 学习. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FeedTagModel.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^TagSelectedBlock)(FeedTagModel *model);

@interface FeedTagView : UIView

@property (strong, nonatomic) UILabel *titleLabel;
@property (strong, nonatomic) UIButton *backButton;
@property (strong, nonatomic) UICollectionView *collectionView;
@property (strong, nonatomic) UIView *containerView;

- (instancetype)initWithTags:(NSArray<FeedTagModel *> *)tags selectedBlock:(TagSelectedBlock)selectedBlock;

@end

NS_ASSUME_NONNULL_END
