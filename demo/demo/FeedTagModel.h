//
//  FeedTagModel.h
//  demo
//
//  Created by zhaoxueliang on 2024/9/14.
//  Copyright © 2024 学习. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface FeedTagModel : NSObject

@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *tagId;
@property (nonatomic, copy) NSArray<FeedTagModel *> *subTags;

@end

NS_ASSUME_NONNULL_END
