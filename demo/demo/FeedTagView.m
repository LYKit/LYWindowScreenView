//
//  FeedTagView.m
//  demo
//
//  Created by zhaoxueliang on 2024/9/14.
//  Copyright © 2024 学习. All rights reserved.
//

#import "FeedTagView.h"
#import "LYWindowScreenView.h"
#import "Masonry.h"

static NSString * const kTagCellIdentifier = @"TagCell";

#pragma mark - FeedTagCell

@interface FeedTagCell : UICollectionViewCell
@property (nonatomic, strong) UILabel *titleLabel;
@end

@implementation FeedTagCell
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.contentView.backgroundColor = [UIColor colorWithRed:0.95 green:0.95 blue:0.95 alpha:1.0];
        self.contentView.layer.cornerRadius = 8;

        self.titleLabel = [[UILabel alloc] init];
        self.titleLabel.textAlignment = NSTextAlignmentCenter;
        self.titleLabel.font = [UIFont systemFontOfSize:14];
        [self.contentView addSubview:self.titleLabel];

        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return self;
}
@end


#pragma mark - FeedTagView

@interface FeedTagView () <UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout>

@property (nonatomic, copy) NSArray<FeedTagModel *> *tags;
@property (nonatomic, copy) TagSelectedBlock selectedBlock;
@property (nonatomic, strong) FeedTagModel *currentParentTag;
@property (nonatomic, copy) NSArray<FeedTagModel *> *currentTags;
@property (nonatomic, strong) UIButton *closeButton;

@end

@implementation FeedTagView

- (instancetype)initWithTags:(NSArray<FeedTagModel *> *)tags selectedBlock:(TagSelectedBlock)selectedBlock {
    self = [super initWithFrame:CGRectZero]; // Frame will be set by constraints
    if (self) {
        self.tags = tags;
        self.currentTags = tags;
        self.selectedBlock = selectedBlock;

        [self setupViews];
        [self updateTitle];
    }
    return self;
}

- (void)setupViews {
    self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.3];

    self.containerView = [[UIView alloc] init];
    self.containerView.backgroundColor = [UIColor whiteColor];
    [self addSubview:self.containerView];

    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [self.containerView addSubview:self.titleLabel];

    self.closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.closeButton setTitle:@"X" forState:UIControlStateNormal];
    [self.closeButton setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
    [self.closeButton addTarget:self action:@selector(closeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.containerView addSubview:self.closeButton];

    self.backButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.backButton setTitle:@"<" forState:UIControlStateNormal];
    self.backButton.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    [self.backButton setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
    [self.backButton addTarget:self action:@selector(backButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.containerView addSubview:self.backButton];

    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    self.collectionView.backgroundColor = [UIColor whiteColor];
    self.collectionView.dataSource = self;
    self.collectionView.delegate = self;
    [self.collectionView registerClass:[FeedTagCell class] forCellWithReuseIdentifier:kTagCellIdentifier];
    [self.containerView addSubview:self.collectionView];

    // --- Constraints ---
    [self.containerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self);
        make.height.mas_equalTo(300);
    }];

    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.containerView).offset(20);
        make.centerX.equalTo(self.containerView);
    }];

    [self.closeButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.containerView).offset(15);
        make.right.equalTo(self.containerView).offset(-15);
        make.width.height.mas_equalTo(30);
    }];

    [self.backButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.titleLabel);
        make.left.equalTo(self.containerView).offset(15);
        make.width.height.mas_equalTo(30);
    }];

    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(20);
        make.left.right.bottom.equalTo(self.containerView);
    }];
}

- (void)updateTitle {
    if (self.currentParentTag) {
        self.titleLabel.text = [NSString stringWithFormat:@"选择你偏好的%@", self.currentParentTag.title];
        self.backButton.hidden = NO;
    } else {
        self.titleLabel.text = @"说说不合适原因，为你减少此类推荐";
        self.backButton.hidden = YES;
    }
}

#pragma mark - Actions

- (void)closeButtonTapped:(id)sender {
    [LYWindowScreenView removeFromSuperview:self];
}

- (void)backButtonTapped:(id)sender {
    self.currentParentTag = nil;
    self.currentTags = self.tags;
    [self.collectionView reloadData];
    [self updateTitle];
}

#pragma mark - UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.currentTags.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    FeedTagCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:kTagCellIdentifier forIndexPath:indexPath];
    FeedTagModel *model = self.currentTags[indexPath.item];
    cell.titleLabel.text = model.title;

    // Adjust cell appearance for primary vs secondary
    if (self.currentParentTag) {
        cell.titleLabel.font = [UIFont systemFontOfSize:14];
        cell.contentView.backgroundColor = [UIColor colorWithRed:0.95 green:0.95 blue:0.95 alpha:1.0];
    } else {
        cell.titleLabel.font = [UIFont systemFontOfSize:16];
        cell.contentView.backgroundColor = [UIColor whiteColor];
        cell.layer.borderColor = [UIColor lightGrayColor].CGColor;
        cell.layer.borderWidth = 1.0;
        cell.layer.cornerRadius = 8;
    }

    return cell;
}

#pragma mark - UICollectionViewDelegate

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    FeedTagModel *model = self.currentTags[indexPath.item];

    if (model.subTags.count > 0) {
        self.currentParentTag = model;
        self.currentTags = model.subTags;
        [self.collectionView reloadData];
        [self updateTitle];
    } else {
        if (self.selectedBlock) {
            self.selectedBlock(model);
        }
        [LYWindowScreenView removeFromSuperview:self];
    }
}

#pragma mark - UICollectionViewDelegateFlowLayout

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat width = collectionView.bounds.size.width;
    if (self.currentParentTag) { // Secondary tags - grid layout
        CGFloat itemWidth = (width - 60) / 2; // 20 padding left, 20 right, 20 spacing
        return CGSizeMake(itemWidth, 40);
    } else { // Primary tags - list layout
        CGFloat itemWidth = width - 40; // 20 padding left, 20 right
        return CGSizeMake(itemWidth, 50);
    }
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(10, 20, 10, 20);
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section {
    return 15;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section {
    return 20;
}

@end
